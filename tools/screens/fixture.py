"""A tiny interactive terminal menu for exercising the driver."""

import os
import signal
import sys
import tty


def draw(*_):
    width, height = os.get_terminal_size()
    lines = [
        "\x1b[1;38;2;119;237;187;48;2;16;32;64mScreen λ ✓\x1b[0m",
        f"{width} × {height}",
        *[
            f"\x1b[38;5;214m> {label}\x1b[0m" if i == choice else f"  {label}"
            for i, label in enumerate(("First", "Second"))
        ],
        result,
        "Ready",
    ]
    os.write(1, ("\x1b[2J\x1b[H" + "\r\n".join(lines)).encode())


choice = 0
result = "Awaiting input"
tty.setraw(0)
os.write(1, b"\x1b[?2004h")
signal.signal(signal.SIGWINCH, draw)
draw()
read = sys.stdin.buffer.read
typed = bytearray()
while key := read(1):
    if key == b"\x03":
        break
    if key == b"\x1b":
        code = read(2)
        if code == b"[2" and read(3) == b"00~":
            data = bytearray()
            while not data.endswith(b"\x1b[201~"):
                data.extend(read(1))
            result = "Paste " + data[:-6].decode().replace("\n", "↵")
        elif code in (b"[A", b"[B"):
            choice = int(code == b"[B")
    elif key == b"\r":
        result = "Typed " + typed.decode()
        typed.clear()
    else:
        typed.extend(key)
        continue
    draw()
