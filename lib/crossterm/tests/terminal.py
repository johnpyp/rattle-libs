"""Exercise a Rattle application in a new, private Linux pseudoterminal."""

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


def resize(fd, columns, rows):
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, columns, 850, 650))


def expect(fd, expected):
    end = time.monotonic() + 3
    received = bytearray()
    while len(received) < len(expected):
        timeout = max(0, end - time.monotonic())
        assert select.select([fd], [], [], timeout)[0], (expected, received)
        received += os.read(fd, len(expected) - len(received))
    assert received == expected, (expected, received)


def use_stdin_as_controlling_terminal():
    fcntl.ioctl(0, termios.TIOCSCTTY, 0)


def use_stdout_as_controlling_terminal():
    fcntl.ioctl(1, termios.TIOCSCTTY, 0)


@contextlib.contextmanager
def terminal(program, *args):
    master, slave = pty.openpty()
    try:
        resize(slave, 87, 33)
        initial = termios.tcgetattr(slave)
        # Verify exact restoration, including non-default control characters.
        initial[6][termios.VINTR] = b"\x1d"
        initial[6][termios.VTIME] = b"\x07"
        termios.tcsetattr(slave, termios.TCSANOW, initial)
        initial = termios.tcgetattr(slave)
        assert initial[3] & termios.ICANON
        # The child cannot inherit the caller's controlling terminal.
        stdin, stdout, setup = slave, slave, None
        if args == ("redirect",):
            stdin = subprocess.DEVNULL
            setup = use_stdout_as_controlling_terminal
        if args == ("redirect-out",):
            stdout = subprocess.PIPE
            setup = use_stdin_as_controlling_terminal
        child = subprocess.Popen(
            [program, *args],
            stdin=stdin,
            stdout=stdout,
            stderr=subprocess.PIPE,
            start_new_session=True,
            preexec_fn=setup,
        )
        try:
            yield master, slave, child
            child.wait(timeout=3)
            assert termios.tcgetattr(slave) == initial, args
        finally:
            if child.poll() is None:
                child.kill()
                child.wait()
            error = child.stderr.read()
            if error:
                print(error.decode(errors="replace"), file=sys.stderr)
            child.stderr.close()
            if child.stdout is not None:
                child.stdout.close()
    finally:
        os.close(slave)
        os.close(master)


def check_raw(program):
    for mode in ("guards", "return", "error", "panic"):
        with terminal(program, mode) as (master, slave, child):
            expect(master, b"ready")
            attrs = termios.tcgetattr(slave)
            assert not attrs[3] & (termios.ICANON | termios.ISIG | termios.ECHO)
            assert not attrs[1] & termios.OPOST
            os.write(master, b"\x03")  # Ctrl-C is input, not a signal in raw mode.
            if mode == "panic":
                expect(master, b"hook\r\n")
            status = child.wait(timeout=3)
            assert (status == 0) == (mode in ("guards", "return")), (mode, status)


def check_events(program):
    with terminal(program, "events") as (master, slave, child):
        expect(master, b"keys")
        os.write(master, b"a\x1b[200~\xce")
        expect(master, b"finish")
        os.write(master, b"\xb2\n\x1b[A\tend\x1b[201~\x1b[I\x1b\xce")
        os.write(master, b"\xbb\x1b[97;5:3u\x1b[<38;200;23M\x1b[O")
        expect(master, b"resize")
        resize(slave, 105, 41)
        expect(master, b"escape")
        os.write(master, b"\x1b")
        assert child.wait(timeout=3) == 0


def check_queries(program):
    keyboard = b"\x1b[?u\x1b[c"
    with terminal(program, "query") as (master, _, child):
        expect(master, b"\x1b[6n")
        os.write(master, b"x\x1b[17;41R")
        expect(master, keyboard)
        os.write(master, b"\x1b[O\x1b[?11u")
        # The following request must wait for this query's device attributes.
        assert not select.select([master], [], [], 0.04)[0]
        os.write(master, b"\x1b[?64;1;4;6c")
        expect(master, keyboard)
        os.write(master, b"\x1b[?1;2c")
        assert child.wait(timeout=3) == 0
    with terminal(program, "timeout") as (master, _, child):
        expect(master, keyboard)
        expect(master, b"\x1b[6n")
        assert child.wait(timeout=4) == 0


def check_multiplex(program):
    with terminal(program, "multiplex") as (master, _, child):
        expect(master, b"first")
        first, rest = "界".encode()[:1], "界".encode()[1:]
        os.write(master, b"x" + first)
        expect(master, b"rest")
        os.write(master, rest)
        assert child.wait(timeout=3) == 0


def check_redirection(program):
    with terminal(program, "redirect") as (master, _, child):
        expect(master, b"redirected")
        os.write(master, b"z")
        assert child.wait(timeout=3) == 0
    with terminal(program, "redirect-out") as (master, _, child):
        expect(master, b"\x1b[6n")
        os.write(master, b"\x1b[9;13R")
        assert child.wait(timeout=3) == 0
        assert child.stdout.read() == b""
    subprocess.run(
        [program, "detached"],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        start_new_session=True,
        check=True,
        timeout=3,
    )


def check_examples(read_key, events):
    with terminal(read_key) as (master, _, child):
        expect(master, b"\x1b[1mPress a key\x1b[0m\r\n")
        os.write(master, b"\x1b[15~")
        expect(master, b"You pressed F5\r\n")
        assert child.wait(timeout=3) == 0

    with terminal(events) as (master, _, child):
        expect(master, (
            b"\x1b[?1049h\x1b[?25l\x1b[?7l\x1b[?2004h"
            b"\x1b[?1000h\x1b[?1002h\x1b[?1003h\x1b[?1015h\x1b[?1006h\x1b[?1004h"
            b"\x1b[2J\x1b[1;1H\x1b[1mTerminal events\x1b[0m  Press q or Esc to quit"
        ))
        os.write(master, b"\x1b[200~\x1b[2J\x1b[201~\x1b[<64;21;11Mq")
        expect(master, b"\x1b[3;1H\x1b[2KPaste 4 bytes")
        expect(master, b"\x1b[3;1H\x1b[2KMouse ScrollUp at 20, 10")
        expect(master, (
            b"\x1b[?1004l\x1b[?1006l\x1b[?1015l\x1b[?1003l\x1b[?1002l\x1b[?1000l"
            b"\x1b[?2004l\x1b[?7h\x1b[0m\x1b[?25h\x1b[?1049l"
        ))
        assert child.wait(timeout=3) == 0


if __name__ == "__main__":
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    check_raw(sys.argv[1])
    check_events(sys.argv[1])
    check_multiplex(sys.argv[1])
    check_queries(sys.argv[1])
    check_examples(sys.argv[2], sys.argv[3])
    check_redirection(sys.argv[1])
