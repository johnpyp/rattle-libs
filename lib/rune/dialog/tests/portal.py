"""Real D-Bus messages, a private desktop portal and no display."""

import os
from pathlib import Path
import subprocess
import sys
import tempfile
import threading


def isolated():
    with tempfile.TemporaryDirectory() as home:
        env = {
            "HOME": home,
            "PATH": "/usr/bin:/bin",
            "XDG_DATA_DIRS": home,
            "XDG_RUNTIME_DIR": home,
            "RUNE_TEST_PRIVATE_BUS": "1",
        }
        subprocess.run(
            ["/usr/bin/dbus-run-session", "--", "/usr/bin/python3", __file__,
             str(Path(sys.argv[1]).resolve()), "private"],
            env=env, timeout=35, check=True,
        )


if __name__ == "__main__" and len(sys.argv) == 2:
    isolated()
    sys.exit(0)

assert os.environ.get("RUNE_TEST_PRIVATE_BUS") == "1"
import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

PORTAL = "org.freedesktop.portal.Desktop"
DESKTOP = "/org/freedesktop/portal/desktop"
CHOOSER = "org.freedesktop.portal.FileChooser"
REQUEST = "org.freedesktop.portal.Request"
OPENED = threading.Event()
CLOSED = threading.Event()
TOKENS = set()


class Request(dbus.service.Object):
    @dbus.service.method(REQUEST, in_signature="", out_signature="")
    def Close(self):
        CLOSED.set()
        self.remove_from_connection()


def response(connection, sender, path, status, uris):
    signal = dbus.lowlevel.SignalMessage(path, REQUEST, "Response")
    signal.set_destination(sender)
    fields = {}
    if uris is not None:
        fields["uris"] = dbus.Array(uris, signature="s", variant_level=1)
    signal.append(status, fields, signature="ua{sv}")
    connection.send_message(signal)
    connection.flush()
    return False


class Portal(dbus.service.Object):
    @dbus.service.method(CHOOSER, in_signature="ssa{sv}", out_signature="o", sender_keyword="sender")
    def SaveFile(self, parent, title, opts, sender):
        assert parent == ("x11:2" if title == "Save notes" else "wayland:~owned")
        assert opts["current_name"] == "draft.txt"
        assert "multiple" not in opts
        return self.choose(title, opts, sender)

    @dbus.service.method(CHOOSER, in_signature="ssa{sv}", out_signature="o", sender_keyword="sender")
    def OpenFile(self, parent, title, opts, sender):
        if title == "Open notes":
            assert parent == "x11:1"
        elif title == "files":
            assert parent == "x11:abc"
            assert opts["multiple"] and opts["accept_label"] == "Attach"
            assert bytes(opts["current_folder"]) == b"/tmp/letter\0"
            assert opts["filters"] == [
                ("Notes", [(0, "*.[mM][dD]"), (0, "*.[tT][xX][tT]"), (1, "text/plain")])
            ], opts
        else:
            assert parent == ""
        if title == "folders":
            assert opts["directory"] and opts["multiple"]
        if title == "denied":
            raise dbus.exceptions.DBusException(
                "no access", name="org.freedesktop.portal.Error.NotAllowed"
            )
        return self.choose(title, opts, sender)

    def choose(self, title, opts, sender):
        token = str(opts["handle_token"])
        assert opts["modal"] and token.startswith("rune_")
        assert token not in TOKENS
        TOKENS.add(token)
        client = sender[1:].replace(".", "_")
        path = f"{DESKTOP}/request/{client}/{token}"
        if title in ("Open notes", "Save notes"):
            if not hasattr(self, "windows"):
                self.windows = {}
            self.windows[title] = sender, path
            if len(self.windows) == 2:
                left, right = self.windows["Open notes"], self.windows["Save notes"]
                assert left[0] != right[0]
                # Even genuine portal traffic for the other window must be ignored.
                response(self.connection, left[0], right[1], 0, ["file:///wrong-window"])
                response(self.connection, right[0], left[1], 1, None)
                response(self.connection, *left, 1, None)
                response(self.connection, *right, 0, ["file:///selected"])
            return path
        if title == "drop" or title == "cancel":
            self.pending = Request(self.connection, path)
            OPENED.set()
            return path
        if title == "files":
            # The result can reach the caller before the method reply.
            response(self.connection, sender, path, 0, ["file:///a%20b", "file:///c+d"])
            response(self.connection, sender, path + "_other", 0, ["file:///unrelated"])
        elif title == "owner_lost":
            GLib.timeout_add(20, lambda: self.connection.release_name(PORTAL) and False)
        else:
            status, uris = {
                "save": (0, ["file:///draft.txt"]),
                "folders": (0, ["file:///tmp/a", "file:///tmp/b"]),
                "dismiss": (1, None),
                "ended": (2, None),
                "invalid": (77, None),
                "empty": (0, []),
                "remote": (0, ["file://another.example/tmp/file"]),
                "extra": (0, ["file:///a", "file:///b"]),
                "owner": (0, ["file:///ok"]),
            }[title]
            if title == "owner":
                # The same signal from a different service is not a reply.
                rogue = dbus.SessionBus(private=True)
                response(rogue, sender, path, 0, ["file:///wrong-sender"])
                rogue.close()
                response(self.connection, sender, path + "_next", 0, ["file:///wrong-request"])
            GLib.timeout_add(20, response, self.connection, sender, path, status, uris)
        return path


def expect(title, expected):
    result = subprocess.run(
        [sys.argv[1], title], capture_output=True, timeout=6, text=True, check=True,
    )
    assert result.stdout.strip() == expected, (title, result.stdout, result.stderr)


def interrupt(title):
    OPENED.clear()
    CLOSED.clear()
    proc = subprocess.Popen([sys.argv[1], title], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    try:
        assert OPENED.wait(3), title
        proc.stdin.write(b"cancel\n")
        proc.stdin.flush()
        assert CLOSED.wait(3), title
        if title == "drop":
            proc.stdin.write(b"closed\n")
            proc.stdin.flush()
        out, _ = proc.communicate(timeout=3)
        assert proc.returncode == 0
        assert out.strip() == (b"" if title == "drop" else b"cancelled")
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait()


def cases():
    expect("files", "selected /a b\nselected /c+d")
    expect("folders", "selected /tmp/a\nselected /tmp/b")
    expect("save", "selected /draft.txt")
    expect("dismiss", "cancelled")
    expect("ended", "cancelled")
    expect("denied", "error AccessDenied")
    expect("empty", "error InvalidResponse")
    expect("invalid", "error InvalidResponse")
    expect("extra", "error InvalidResponse")
    expect("remote", "error NonLocalPath")
    expect("owner", "selected /ok")
    interrupt("cancel")
    interrupt("drop")
    os.environ.update(RUNE_FIRST="1", RUNE_SECOND="2")
    expect("windows", "selected /selected\ncancelled")
    expect("owner_lost", "error Disconnected")


def run():
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus(private=True)
    name = dbus.service.BusName(PORTAL, bus)
    portal = Portal(bus, DESKTOP)
    loop = GLib.MainLoop()
    errors = []

    def invoke():
        try:
            cases()
        except BaseException as error:
            errors.append(error)
        finally:
            GLib.idle_add(loop.quit)

    thread = threading.Thread(target=invoke)
    thread.start()
    loop.run()
    thread.join()
    portal.remove_from_connection()
    del name
    bus.close()
    if errors:
        raise errors[0]


if __name__ == "__main__":
    run()
