"""Drive the public adapter and its example programs in private Linux PTYs."""

import base64
import contextlib
import fcntl
import os
import pty
import resource
import select
import struct
import subprocess
import sys
import termios
import time
import zlib


RESET = b"\x1b[0m"
HIDE = b"\x1b[?25l"
SHOW = b"\x1b[?25h"
HOME = b"\x1b[1;1H"
ENTER = b"\x1b[?1049h" + RESET
LEAVE = RESET + SHOW + b"\x1b[?1049l"
ENABLE = b"\x1b[?2004h\x1b[?1004h\x1b[?1000h\x1b[?1002h\x1b[?1003h\x1b[?1015h\x1b[?1006h"
DISABLE = b"\x1b[?1006l\x1b[?1015l\x1b[?1003l\x1b[?1002l\x1b[?1000l\x1b[?1004l\x1b[?2004l"
QUERY = b"\x1b[?u\x1b[c"
SUPPORTED = b"\x1b[?0u\x1b[?1;2c"
START = ENTER + ENABLE + b"\x1b[>3u"
STOP = b"\x1b[<1u" + DISABLE + LEAVE
DONE = b"restored\r\n"


def resize(fd, columns, rows):
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, columns, 280, 144))


def expect(fd, expected):
    deadline = time.monotonic() + 4
    data = bytearray()
    while len(data) < len(expected):
        timeout = max(0, deadline - time.monotonic())
        assert select.select([fd], [], [], timeout)[0], (expected, data)
        data.extend(os.read(fd, len(expected) - len(data)))
    assert data == expected, (expected, data)


def frame(fd):
    """Collect a widget frame without depending on its exact border glyphs."""
    data = bytearray()
    while not data.endswith(HIDE):
        assert len(data) < 8192 and select.select([fd], [], [], 3)[0], data
        data.extend(os.read(fd, 1))
    return data


@contextlib.contextmanager
def terminal(program, *args, readonly=False, color=True, panic=False, profile=None):
    master, slave = pty.openpty()
    try:
        resize(slave, 35, 9)
        original = termios.tcgetattr(slave)
        original[6][termios.VINTR] = b"\x1d"
        original[6][termios.VTIME] = b"\x07"
        termios.tcsetattr(slave, termios.TCSANOW, original)
        original = termios.tcgetattr(slave)
        output = os.open(os.ttyname(slave), os.O_RDONLY | os.O_NOCTTY) if readonly else slave
        try:
            child = subprocess.Popen(
                [program, *args],
                stdin=slave,
                stdout=output,
                stderr=subprocess.PIPE,
                start_new_session=True,
                env=profile if profile is not None else dict(os.environ, NO_COLOR="" if color else "1"),
            )
        finally:
            if readonly:
                os.close(output)
        try:
            yield master, slave, original
            code = child.wait(timeout=3)
            assert (code != 0) == panic, (args, code)
            assert termios.tcgetattr(slave) == original, args
            assert not select.select([master], [], [], 0)[0], os.read(master, 1024)
        finally:
            if child.poll() is None:
                child.kill()
                child.wait()
            error = child.stderr.read()
            child.stderr.close()
            if panic:
                assert b"controlled panic" in error, error
            elif error:
                print(error.decode(errors="replace"), file=sys.stderr)
    finally:
        os.close(slave)
        os.close(master)


def lifecycle(program):
    # The terminal descriptor is valid and accepts raw mode but write fails.
    with terminal(program, "startup", readonly=True):
        pass
    detached = subprocess.run(
        [program, "startup"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
        start_new_session=True, timeout=3, check=True,
    )
    assert detached.stdout == b""
    with terminal(program, "inline-timeout") as (fd, _, _):
        expect(fd, RESET + b"\x1b[6n" + RESET + SHOW + DONE)
    with terminal(program, "restore") as (fd, _, _):
        expect(fd, ENTER + HIDE + b"buffered" + LEAVE + ENTER + HIDE + LEAVE + DONE)
    with terminal(program, "cancel") as (fd, slave, _):
        expect(fd, ENTER + HOME + b"cancel" + HIDE)
        raw = termios.tcgetattr(slave)
        assert not raw[3] & (termios.ICANON | termios.ISIG | termios.ECHO)
        os.write(fd, b"\x03")
        expect(fd, SHOW + LEAVE + DONE)
    with terminal(program, "panic", panic=True) as (fd, _, _):
        expect(fd, QUERY)
        os.write(fd, SUPPORTED)
        expect(fd, START + HIDE + STOP + b"previous hook\r\n")


def viewports(program):
    with terminal(program, "resize") as (fd, slave, _):
        expect(fd, ENTER + HOME + b"one" + SHOW + b"\x1b[3;5H")
        resize(slave, 45, 12)
        expect(fd, b"\x1b[2J" + HOME + b"one" + HIDE + b"\x1b[6n")
        os.write(fd, b"x\x1b[4;7R")
        expect(fd, LEAVE + DONE)
    with terminal(program, "fixed") as (fd, _, _):
        expect(fd, RESET + b"\x1b[4;3Hfixed" + HIDE + RESET + SHOW + DONE)
    with terminal(program, "inline") as (fd, _, _):
        expect(fd, RESET + b"\x1b[6n")
        os.write(fd, b"\x1b[3;7R")
        expect(fd, b"\n\x1b[3;1Hhere" + HIDE + b"\x1b[3;5r\x1b[1T\x1b[r")
        expect(fd, b"\x1b[3;1H\x1b[38;5;2mlog" + RESET + RESET + SHOW + DONE)


def modes(program):
    for reply in (b"", b"\x1b[?1;2c"):
        with terminal(program, "fallback") as (fd, _, _):
            expect(fd, QUERY)
            os.write(fd, reply)
            expect(fd, ENTER + ENABLE + HOME + b"fallback" + HIDE + DISABLE + LEAVE + DONE)
    with terminal(program, "suspend") as (fd, slave, initial):
        expect(fd, QUERY)
        os.write(fd, b"\x1b[I" + SUPPORTED + b"\x1b[200~a\x1b[2J\x1b[201~\x1b[<0;7;2M")
        line = HOME + b"\x1b[1mkeep" + RESET + HIDE
        expect(fd, START + line + STOP + b"editor\r\n")
        assert termios.tcgetattr(slave) == initial
        resize(slave, 45, 12)
        os.write(fd, b"ok\n")
        expect(fd, b"ok\r\n" + START + b"\x1b[2J" + line + STOP + DONE)


def examples(hello, inspect):
    for color in (True, False):
        with terminal(hello, color=color) as (fd, _, _):
            label = b"Press any key to exit"
            if color:
                label = b"\x1b[38;5;6m" + label + RESET
            expect(fd, ENTER + HOME + label + HIDE)
            os.write(fd, b"q")
            expect(fd, LEAVE)
    with terminal(inspect) as (fd, slave, initial):
        expect(fd, QUERY)
        os.write(fd, SUPPORTED)
        expect(fd, START)
        first = frame(fd)
        assert b"Input inspector" in first and b"\x1b[38;2;72;191;178m" in first
        os.write(fd, b"e")
        expect(fd, STOP + b"Enter a label\r\n")
        assert termios.tcgetattr(slave) == initial
        os.write(fd, b"Ocean\n")
        expect(fd, b"Ocean\r\n" + START)
        assert b"Ocean" in frame(fd)
        os.write(fd, b"\x03")
        expect(fd, SHOW + STOP)


def png_tile(encoded):
    """Check the two lossless protocols independently with the Python stdlib."""
    raw = base64.b64decode(encoded, validate=True)
    assert raw.startswith(b"\x89PNG\r\n\x1a\n")
    body = bytearray()
    offset = 8
    while offset < len(raw):
        length, tag = struct.unpack_from(">I4s", raw, offset)
        payload = raw[offset+8:offset+8+length]
        checksum, = struct.unpack_from(">I", raw, offset+8+length)
        assert zlib.crc32(tag + payload) == checksum
        offset += length + 12
        if tag == b"IHDR":
            assert struct.unpack(">IIBBBBB", payload) == (16, 16, 8, 6, 0, 0, 0)
        elif tag == b"IDAT":
            body.extend(payload)
    expected = bytearray(65 * 16)  # no row filter, 16 RGBA pixels
    expected[1:65] = b"\xff\0\0\xff" * 16
    expected[6*65+5:6*65+9] = b"\0\xff\0\xff"
    expected[-4:] = b"\0\0\xff\xff"
    assert zlib.decompress(body) == expected
    return len(raw)


def upload(data, protocol, image_id):
    start = b"\x1b7\x1b[2;5H  \x1b[2;5H"
    end = b"\x1b8" + HIDE
    assert data.startswith(start) and data.endswith(end), data
    wire = data[len(start):-len(end)]
    if protocol == "kitty":
        prefix = f"\x1b_Ga=T,f=100,i={image_id},c=2,r=1,C=1,q=2,m=0;".encode()
        assert wire.startswith(prefix) and wire.endswith(b"\x1b\\")
        png_tile(wire[len(prefix):-2])
    elif protocol == "iterm":
        header, payload = wire.split(b":")
        assert payload.endswith(b"\x07")
        size = png_tile(payload[:-1])
        assert header == f"\x1b]1337;File=inline=1;size={size};width=2;height=1;preserveAspectRatio=1".encode()
    else:
        # Red horizontal stripe, one green and one blue pixel. The bottom
        # band is only four pixels high and has no trailing line advance.
        assert wire == (
            b'\x1bP0;1q"1;1;16;16#0;2;100;0;0#0!16@-'
            b"#1;2;0;100;0#1?@-#2;2;0;0;100#2!15?G\x1b\\"
        ), wire


def graphics(program):
    attrs = b"\x1b[?0u\x1b[?62;4;22;28;52c"
    plain = {"TERM": "xterm-256color"}
    kitty = {"TERM": "xterm-kitty"}
    fallback = b"\x1b[2;5Hx\xc2\xb2"
    for expected, profile, reply, pixels in [
        ("kitty", kitty, SUPPORTED, True),
        ("kitty", {"TERM": "xterm-ghostty"}, SUPPORTED, False),
        ("iterm", {**plain, "TERM_PROGRAM": "iTerm.app"}, attrs, True),
        ("iterm", {**plain, "TERM_PROGRAM": "WezTerm"}, SUPPORTED, True),
        ("sixel", {"TERM": "foot"}, attrs, True),
        (None, {"TERM": "foot"}, attrs, False),
        (None, plain, SUPPORTED, True),
        (None, {**kitty, "TMUX": "session"}, attrs, True),
        (None, {"TERM": "screen-256color"}, attrs, True),
        (None, {**kitty, "NO_COLOR": "1"}, SUPPORTED, True),
    ]:
        with terminal(program, "graphics", profile=profile) as (fd, slave, _):
            expect(fd, QUERY)
            if not pixels:
                fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 9, 35, 0, 0))
            os.write(fd, reply)
            expect(fd, START + fallback)
            if not expected:
                # Identical text frames and cursor state emit no more bytes.
                expect(fd, HIDE + STOP + DONE)
                continue
            upload(frame(fd), expected, 1)
            # The next frame reuses the same image and cursor. The next
            # bytes must belong to the overlay, with no intervening escape.
            if expected == "kitty":
                expect(fd, b"\x1b_Ga=d,d=I,i=1,q=2\x1b\\")
            expect(fd, fallback + HIDE)
            upload(frame(fd), expected, 2)
            if expected == "kitty":
                expect(fd, b"\x1b_Ga=d,d=I,i=2,q=2\x1b\\")
            expect(fd, STOP + DONE)


if __name__ == "__main__":
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    lifecycle(sys.argv[1])
    viewports(sys.argv[1])
    modes(sys.argv[1])
    graphics(sys.argv[1])
    examples(sys.argv[2], sys.argv[3])
