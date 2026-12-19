"""Synchronous X11 client restricted to one authenticated, owned Xvfb.

The small set of layouts here follows X11/Xproto.h and extensions/xtestproto.h.
Use an explicit Unix socket and a per-server cookie. No process DISPLAY, Xlib
error handlers or clipboard state are inherited or changed.
"""

import os
import secrets
import socket
from struct import pack, unpack_from


def authority(path):
    """Write a private Xauthority record before Xvfb assigns its display number."""
    cookie = secrets.token_bytes(16)
    with path.open("xb") as out:
        os.fchmod(out.fileno(), 0o600)
        out.write(pack(">HHH", 0xFFFF, 0, 0))  # FamilyWild, empty address and display
        for field in (b"MIT-MAGIC-COOKIE-1", cookie):
            out.write(pack(">H", len(field)) + field)
    return cookie


def _padded(data):
    return data + bytes(-len(data) % 4)


def _word(data, offset):
    return unpack_from("<I", data, offset)[0]


class Gone(RuntimeError):
    """A candidate window closed between enumeration and inspection."""


class Display:
    def __init__(self, server, number, cookie, timeout):
        self._socket = socket.socket(socket.AF_UNIX)
        self._socket.settimeout(timeout)
        self._sequence = 0
        try:
            self._socket.connect(f"/tmp/.X11-unix/X{number}")
            peer = self._socket.getsockopt(socket.SOL_SOCKET, socket.SO_PEERCRED, 12)
            pid, uid, _ = unpack_from("iII", peer)
            if server.poll() is not None or pid != server.pid or uid != os.getuid():
                raise RuntimeError("Refusing any display except this test's Xvfb.")
            self._open(cookie)
        except BaseException:
            self.close()
            raise

    def close(self):
        self._socket.close()

    def _open(self, cookie):
        method = b"MIT-MAGIC-COOKIE-1"
        header = pack("<cxHHHHxx", b"l", 11, 0, len(method), len(cookie))
        self._socket.sendall(header + _padded(method) + _padded(cookie))
        success, _, _, _, units = unpack_from("<BBHHH", self._read(8))
        setup = self._read(units * 4)
        if success != 1:
            raise RuntimeError("Xvfb rejected the private display connection.")
        vendor = unpack_from("<H", setup, 16)[0]
        offset = 32 + ((vendor + 3) & ~3)
        formats = setup[21]
        depths = {setup[i]: setup[i + 1] for i in range(offset, offset + 8 * formats, 8)}
        root = setup[offset + formats * 8 :]
        if setup[22] != 0 or root[38] != 24 or depths.get(24) != 32:
            raise RuntimeError("Expected a little-endian 24-bit Xvfb screen.")
        self.root = _word(root, 0)
        self._drag_source = _word(setup, 4)  # XID base assigned to this connection
        self.size = unpack_from("<HH", root, 20)
        extension = self._named(98, b"XTEST")
        if not extension[8]:
            raise RuntimeError("The disposable server does not offer XTEST.")
        self._xtest = extension[9]
        self._request(self._xtest, pack("<BxH", 2, 2))
        self._title = _word(self._named(16, b"_NET_WM_NAME"), 8)
        self._keys, self._spare = self._keyboard(setup[26], setup[27])

    def _read(self, count):
        if count > 64 * 1024 * 1024:
            raise RuntimeError("Xvfb reply exceeded the frame budget.")
        data = bytearray(count)
        tail = memoryview(data)
        while tail:
            n = self._socket.recv_into(tail)
            if not n:
                raise RuntimeError("Lost the private Xvfb connection.")
            tail = tail[n:]
        return data

    def _named(self, opcode, name):
        return self._request(opcode, pack("<Hxx", len(name)) + _padded(name))

    def _request(self, opcode, body=b"", detail=0, *, reply=True):
        self._sequence = (self._sequence + 1) & 0xFFFF
        self._socket.sendall(pack("<BBH", opcode, detail, 1 + len(body) // 4) + body)
        if not reply:
            return
        while True:
            data = self._read(32)
            if data[0] == 0:
                if data[1] in (3, 9):
                    raise Gone(f"Window {_word(data, 4)} vanished.")
                raise RuntimeError(f"X11 request {data[10]} failed with error {data[1]}.")
            if data[0] == 1:
                if unpack_from("<H", data, 2)[0] != self._sequence:
                    raise RuntimeError("Xvfb replied out of order.")
                data.extend(self._read(_word(data, 4) * 4))
                return data
            # MappingNotify can arrive even without an event subscription.

    def _keyboard(self, first, last):
        count = last - first + 1
        reply = self._request(101, pack("<BBxx", first, count))
        keys, spare = {}, []
        stride = reply[1] * 4
        for i in range(count):
            start = 32 + i * stride
            if not any(reply[start : start + stride]):
                spare.append(first + i)
            # Use the base and shifted levels of the private US keyboard.
            for level in range(min(2, reply[1])):
                symbol = _word(reply, start + level * 4)
                if symbol:
                    keys.setdefault(symbol, (first + i, bool(level)))
        return keys, spare

    def add_characters(self, symbols):
        # Only allocate unbound keycodes on this disposable Xvfb. Never
        # recycle one while the client may have earlier key events pending.
        missing = [sym for sym in dict.fromkeys(symbols) if sym not in self._keys]
        if len(missing) > len(self._spare):
            raise ValueError("Not enough unassigned keys on this Xvfb for the requested characters.")
        for symbol in missing:
            code = self._spare.pop(0)
            self._request(100, pack("<BBxxII", code, 2, symbol, symbol), 1, reply=False)
            self._keys[symbol] = (code, False)

    def windows(self):
        children = self._request(15, pack("<I", self.root))
        count = unpack_from("<H", children, 16)[0]
        for child in reversed(unpack_from(f"<{count}I", children, 32)):
            try:
                props = self._request(3, pack("<I", child))
                if props[26] == 2 and not props[27] and props[12] == 1:
                    yield child, self.geometry(child), self.title(child)
            except Gone:
                continue

    def geometry(self, window):
        data = self._request(14, pack("<I", window))
        return unpack_from("<hhHH", data, 12)

    def title(self, window):
        for prop in (self._title, 39):  # WM_NAME
            data = self._request(20, pack("<IIIII", window, prop, 0, 0, 1024))
            if data[1] == 8:
                return data[32 : 32 + _word(data, 16)].decode("utf-8", errors="replace")
        return ""

    def close_window(self, window):
        protocols = _word(self._named(16, b"WM_PROTOCOLS"), 8)
        delete = _word(self._named(16, b"WM_DELETE_WINDOW"), 8)
        # ClientMessage with 32-bit data, timestamp CurrentTime.
        event = pack("<BBxxIII16x", 33, 32, window, protocols, delete)
        self._request(25, pack("<II", window, 0) + event, reply=False)

    def drop_files(self, window, x, y, uris):
        """Send one XDND v5 copy transaction on the private display."""
        if not 0 < len(uris) <= 65535 * 4 - 24:
            raise ValueError("URI list must fit a single X11 ChangeProperty request.")
        source = self._drag_source
        names = (b"XdndSelection", b"text/uri-list", b"XdndActionCopy", b"XdndEnter",
                 b"XdndPosition", b"XdndStatus", b"XdndDrop", b"XdndFinished")
        selection, mime, copy, enter, position, status, drop, done = (
            _word(self._named(16, name), 8) for name in names
        )

        def send(event):
            self._request(25, pack("<II", window, 0) + event, reply=False)

        def message(atom, a=0, b=0, c=0, d=0):
            send(pack("<BBxx7I", 33, 32, window, atom, source, a, b, c, d))

        def receive(kind):
            while True:
                event = self._read(32)
                code = event[0] & 127
                if code == kind:
                    return event
                if code not in (29, 34):  # SelectionClear, MappingNotify
                    raise AssertionError(f"Unexpected XDND event {code} (detail {event[1]}).")

        def accepted(atom):
            event = receive(33)
            if unpack_from("<III", event, 4) != (source, atom, window) or not _word(event, 16) & 1:
                raise AssertionError("The window did not accept the XDND file selection.")

        # Unmapped source window. It owns only XdndSelection, never CLIPBOARD.
        self._request(1, pack("<IIhhHHHHII", source, self.root, 0, 0, 1, 1, 0, 1, 0, 0), reply=False)
        try:
            self._request(22, pack("<III", source, selection, 0), reply=False)
            self.move(x, y)
            message(enter, 5 << 24, mime)
            message(position, 0, x << 16 | y, 0, copy)
            accepted(status)
            message(drop)
            timestamp, owner, client, which, target, prop = unpack_from("<6I", receive(30), 4)
            if (owner, client, which, target) != (source, window, selection, mime) or not prop:
                raise AssertionError("Unexpected XDND selection request.")
            body = pack("<IIIBxxxI", window, prop, mime, 8, len(uris))
            self._request(18, body + _padded(uris), reply=False)
            send(pack("<Bxxx5I8x", 31, timestamp, window, selection, mime, prop))
            accepted(done)
        finally:
            self._request(4, pack("<I", source), reply=False)

    def focus(self, window):
        self._request(42, pack("<II", window, 0), 1, reply=False)
        self.check_focus(window)

    def check_focus(self, window):
        if _word(self._request(43), 8) != window:
            raise RuntimeError("The test window no longer has input focus.")

    def resize(self, window, width, height):
        # X, Y, width, height and stack mode (Above). No window manager.
        self._request(12, pack("<IHxxiiIII", window, 0x4F, 0, 0, width, height, 0), reply=False)

    def capture(self, window):
        _, _, width, height = self.geometry(window)
        if not (0 < width <= self.size[0] and 0 < height <= self.size[1]):
            raise RuntimeError("The client window is outside the private screen.")
        data = self._request(73, pack("<IhhHHI", window, 0, 0, width, height, 0xFFFFFFFF), 2)
        if data[1] not in (24, 32) or len(data) != 32 + width * height * 4:
            raise RuntimeError("Unexpected Xvfb ZPixmap format.")
        rgb = bytearray(width * height * 3)
        rgb[::3], rgb[1::3], rgb[2::3] = data[34::4], data[33::4], data[32::4]
        return width, height, bytes(rgb)

    def _fake(self, kind, detail, x=0, y=0, *, delay_ms=0):
        root = self.root if kind == 6 else 0
        body = pack("<BBxxII8xhh8x", kind, detail, delay_ms, root, x, y)
        self._request(self._xtest, body, 2, reply=False)

    def move(self, x, y):
        self._fake(6, 0, x, y)

    def button(self, number, down):
        self._fake(4 if down else 5, number)

    def chord(self, codes):
        # SDL2's X11_KeyRepeat ignores a release if any queued press of
        # that key is less than 2 ms later. Let the X server time the first
        # press of each chord, including modifiers, even under client load.
        for i, code in enumerate(codes):
            self._fake(2, code, delay_ms=3 if i == 0 else 0)
        for code in reversed(codes):
            self._fake(3, code)

    def lookup(self, symbol):
        if symbol not in self._keys:
            raise ValueError(f"Keysym {symbol:#x} has no key on this Xvfb keyboard.")
        return self._keys[symbol]
