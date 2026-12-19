"""Two synthetic input devices for the disposable headless Sway test seat."""

from array import array
from contextlib import contextmanager
import tempfile
import socket
from struct import pack, unpack
import time


def words(*values):
    return pack(f"={len(values)}I", *values)


def message(sock, target, opcode, data=b"", fd=None):
    frame = words(target, ((len(data) + 8) << 16) | opcode) + data
    if fd is None:
        sock.sendall(frame)
    else:
        assert sock.sendmsg(
            [frame], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, array("i", [fd]))]
        ) == len(frame)


def string(text):
    value = text.encode() + b"\0"
    return words(len(value)) + value + bytes(-len(value) % 4)


def registry(sock):
    message(sock, 1, 1, words(2))  # wl_display.get_registry
    message(sock, 1, 0, words(3))  # finish enumerating before binding
    globals_ = {}
    while True:
        obj, header = unpack("=II", sock.recv(8, socket.MSG_WAITALL))
        data = sock.recv((header >> 16) - 8, socket.MSG_WAITALL)
        if obj == 3:
            return globals_
        if obj == 2 and (header & 65535) == 0:
            identifier, length = unpack("=II", data[:8])
            globals_[data[8 : 7 + length].decode()] = identifier


@contextmanager
def devices(home, path):
    assert path.parent == home and home.name.startswith("rune-layer-")
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(3)
        sock.connect(str(path))
        names = registry(sock)
        for obj, name in enumerate(
            ("wl_seat", "zwlr_virtual_pointer_manager_v1", "zwp_virtual_keyboard_manager_v1"), 4
        ):
            message(sock, 2, 0, words(names[name]) + string(name) + words(1, obj))
        message(sock, 5, 0, words(4, 7))
        message(sock, 6, 0, words(4, 8))
        keymap = b"""xkb_keymap {
          xkb_keycodes { include "evdev+aliases(qwerty)" };
          xkb_types { include "complete" };
          xkb_compatibility { include "complete" };
          xkb_symbols { include "pc+us" };
        };\0"""
        with tempfile.TemporaryFile(dir=home) as fixture:
            fixture.write(keymap)
            fixture.seek(0)
            message(sock, 8, 0, words(1, len(keymap)), fixture.fileno())
        yield sock


def click(sock, x, y):
    now = int(time.monotonic() * 1000) & 0xFFFFFFF
    message(sock, 7, 1, words(now, x, y, 800, 480))
    message(sock, 7, 4)
    for down in (1, 0):
        message(sock, 7, 2, words(now + 2 - down, 0x110, down))
        message(sock, 7, 4)


def press(sock, code):
    now = int(time.monotonic() * 1000) & 0xFFFFFFF
    for down in (1, 0):
        message(sock, 8, 1, words(now + 1 - down, code, down))


@contextmanager
def input_method(home, path):
    """Offer a mock input method only to the disposable seat."""
    assert path.parent == home and home.name.startswith("rune-layer-")
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(3)
        sock.connect(str(path))
        names = registry(sock)
        for obj, name in enumerate(("wl_seat", "zwp_input_method_manager_v2"), 4):
            message(sock, 2, 0, words(names[name]) + string(name) + words(1, obj))
        message(sock, 5, 0, words(4, 6))
        message(sock, 1, 0, words(7))
        while True:
            obj, opcode = receive(sock)
            if obj == 7:
                break
        yield sock


def receive(sock):
    obj, header = unpack("=II", sock.recv(8, socket.MSG_WAITALL))
    data = sock.recv((header >> 16) - 8, socket.MSG_WAITALL)
    assert obj != 1 or (header & 65535) != 0, data
    return obj, header & 65535


def compose(sock, phase, check, home):
    phase("ime")
    serial = 0
    active = False
    while True:
        obj, opcode = receive(sock)
        if obj != 6:
            continue
        if opcode == 0:
            active = True
        elif opcode == 5:
            serial += 1
            if active:
                break
        assert opcode != 6, "input method unavailable"

    message(sock, 6, 1, string("日本") + words(3, 6))
    message(sock, 6, 3, words(serial))
    check(lambda: (home / "preedit").exists(), "UTF-8 composition")
    message(sock, 6, 0, string("日本"))
    message(sock, 6, 3, words(serial))
    check(lambda: (home / "text").read_text() == "日本", "IME commit")
    phase("blur")
    while receive(sock) != (6, 1):
        pass
