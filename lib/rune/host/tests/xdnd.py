"""A receiving X11 client on the driver's authenticated, disposable Xvfb."""

from pathlib import Path
from struct import pack, unpack_from
import sys

from tools.desktop import Desktop


class Receiver:
    """Synchronous XDND v5 peer. The test owns both ends of this selection."""

    def __init__(self, desk):
        self.desk = desk
        # Deliberately use the driver's verified private connection. No
        # display lookup, system clipboard or external file manager.
        self.display = d = desk._input()
        self.window = d._drag_source + 1
        self.atoms = {}
        for name in (
            "XdndAware", "XdndSelection", "XdndActionCopy", "XdndEnter", "XdndPosition",
            "XdndStatus", "XdndDrop", "XdndFinished", "XdndLeave", "text/uri-list",
            "UTF8_STRING", "INCR", "RUNE_TEST",
        ):
            self.atoms[name] = unpack_from("<I", d._named(16, name.encode()), 8)[0]
        # A second window at x=300. Subscribe to PropertyNotify for INCR.
        d._request(1, pack("<IIhhHHHHIII", self.window, d.root, 300, 0, 160, 128,
                           0, 1, 0, 1 << 11, 1 << 22), reply=False)
        d._request(18, pack("<IIIBxxxII", self.window, self.atoms["XdndAware"],
                            4, 32, 1, 5), reply=False)
        d._request(8, pack("<I", self.window), reply=False)
        self.serial = 0

    def event(self, kind):
        while True:
            event = self.display._read(32)
            code = event[0] & 127
            if code == kind:
                return event
            assert code in (28, 34), (kind, code, event)

    def message(self, name):
        window, atom, *data = unpack_from("<7I", self.event(33), 4)
        assert (window, atom) == (self.window, self.atoms[name]), (name, window, atom, data)
        return data

    def reply(self, name, *data):
        event = pack("<BBxx7I", 33, 32, self.source, self.atoms[name], self.window, *data)
        self.display._request(25, pack("<II", self.source, 0) + event, reply=False)

    def enter(self, x):
        self.serial += 1
        self.desk.move(x, 60)
        self.display.button(1, True)
        self.desk.wait_for_title(f"Dragging {self.serial}")
        self.display.move(330, 60)
        self.source, version, *formats = self.message("XdndEnter")
        assert version >> 24 == 5
        pos = self.message("XdndPosition")
        assert pos == [self.source, 0, (330 << 16) | 60, 0, self.atoms["XdndActionCopy"]]
        return formats

    def read(self):
        prop = self.atoms["RUNE_TEST"]
        reply = self.display._request(20, pack("<5I", self.window, prop, 0, 0, 65535), detail=1)
        typ, remaining, count = unpack_from("<3I", reply, 8)
        assert remaining == 0
        return typ, reply[32:32 + count * (reply[1] // 8)]

    def copy(self, x, mime):
        target = self.atoms[mime]
        assert target in self.enter(x)
        copy = self.atoms["XdndActionCopy"]
        self.reply("XdndStatus", 1, 0, 0, copy)
        self.display.button(1, False)
        assert self.message("XdndDrop")[0] == self.source
        request = (self.window, self.atoms["XdndSelection"], target, self.atoms["RUNE_TEST"])
        self.display._request(24, pack("<5I", *request, 0), reply=False)
        assert unpack_from("<4I", self.event(31), 8) == request
        typ, body = self.read()
        if typ == self.atoms["INCR"]:
            expected, = unpack_from("<I", body)
            body = bytearray()
            while True:
                event = self.event(28)
                if event[16] == 1:  # PropertyDelete
                    continue
                assert unpack_from("<II", event, 4) == (self.window, request[3])
                typ, chunk = self.read()
                assert typ == target and len(chunk) <= 65536
                if not chunk:
                    break
                body.extend(chunk)
            assert len(body) == expected
        assert typ == target
        self.reply("XdndFinished", 1, copy, 0, 0)
        self.desk.wait_for_title(f"Copied {self.serial}")
        return bytes(body)

    def preview(self):
        """Reverse the direction. Only the filename preview is requested."""
        app = self.desk._window
        uri = self.atoms["text/uri-list"]
        selection = self.atoms["XdndSelection"]
        copy = self.atoms["XdndActionCopy"]

        def send(name, *words):
            data = pack("<BBxx7I", 33, 32, app, self.atoms[name], self.window, *words)
            self.display._request(25, pack("<II", app, 0) + data, reply=False)

        self.display._request(22, pack("<III", self.window, selection, 0), reply=False)
        send("XdndEnter", 5 << 24, uri, 0, 0)
        send("XdndPosition", 0, (40 << 16) | 60, 0, copy)
        # SDL acknowledges the offered type. Rune then makes a separate
        # selection request to learn the paths without committing a drop.
        assert self.message("XdndStatus")[0] == app
        when, owner, reader, which, mime, prop = unpack_from("<6I", self.event(30), 4)
        assert (owner, which, mime) == (self.window, selection, uri)
        assert reader != app
        paths = b"file:///tmp/first%20photo.png\r\nfile:///tmp/image.gif\r\n"
        payload = pack("<IIIBxxxI", reader, prop, mime, 8, len(paths))
        self.display._request(18, payload + paths + bytes(-len(paths) % 4), reply=False)
        reply = pack("<Bxxx5I8x", 31, when, reader, selection, mime, prop)
        self.display._request(25, pack("<II", reader, 0) + reply, reply=False)
        self.desk.wait_for_title("Preview 40 60")
        send("XdndPosition", 0, (90 << 16) | 40, 0, copy)
        assert self.message("XdndStatus")[0] == app
        self.desk.wait_for_title("Preview 90 40")
        send("XdndLeave", 0, 0, 0, 0)
        self.desk.wait_for_title("Left without a drop")
        self.display._request(22, pack("<III", 0, selection, 0), reply=False)

    def decline(self):
        self.enter(20)
        self.reply("XdndStatus", 0, 0, 0, 0)
        self.display.button(1, False)
        assert self.message("XdndLeave")[0] == self.source
        self.desk.wait_for_title(f"NotAccepted {self.serial}")

    def escape(self):
        self.enter(20)
        self.desk.send("Escape")
        self.desk.wait_for_title(f"Escaped {self.serial}")
        self.display.button(1, False)


if __name__ == "__main__":
    with Desktop([Path(sys.argv[1]).absolute()], width=240, height=128) as desk:
        receiver = Receiver(desk)
        receiver.decline()
        receiver.escape()
        assert receiver.copy(20, "text/uri-list") == b"file:///tmp/a%20%231\r\nfile:///tmp/b%C3%A9\r\n"
        assert receiver.copy(120, "UTF8_STRING") == "日本".encode() * 60_000
        receiver.preview()
        desk.close_window()
        desk.wait_for_exit()
