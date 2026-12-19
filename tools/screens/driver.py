"""One tmux server and one pane per screen. No default tmux commands."""

import json
import math
import os
from pathlib import Path
import re
import secrets
import shutil
import stat
import subprocess
import sys
import tempfile
import time

from . import snapshots

_CONFIG = """set -g status off
set -g default-terminal tmux-256color
set -g set-clipboard off
set -g remain-on-exit on
set -g remain-on-exit-format ""
"""

# tmux can interpret a single argument as a shell command and semicolons
# as command separators. Keep the entire application argv out of its parser.
_LAUNCH = """import json, os
with open("command.json", encoding="utf-8") as source:
    argv, cwd, env = json.load(source)
os.unlink("command.json")
os.chdir(cwd)
os.execvpe(argv[0], argv, {**os.environ, **env, "PWD": os.getcwd()})
"""


def _private(path):
    info = path.lstat()
    if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid() or info.st_mode & 0o077:
        raise ValueError(f"Refusing non-private screen directory {path}")
    return path


def _directory(name, create):
    # A short path fits Unix socket limits even in deep Bazel runfiles.
    base = Path("/tmp") / f"rattle-screens-{os.getuid()}"
    base.mkdir(mode=0o700, exist_ok=True)
    _private(base)
    if name is None and create:
        return Path(tempfile.mkdtemp(dir=base, prefix=".run-"))
    if not name or not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_-]{0,39}", name):
        raise ValueError(
            "Use a screen name of 1–40 letters, digits, underscores or dashes, starting with a letter or digit."
        )
    path = base / name
    try:
        if create:
            path.mkdir(mode=0o700)
        return _private(path)
    except FileExistsError:
        raise ValueError(f"Screen {name!r} is already in use. Stop it or choose another name.") from None
    except FileNotFoundError:
        raise ValueError(f"No screen named {name!r}.") from None


def _dimensions(width, height):
    if any(not isinstance(value, int) or value < 1 for value in (width, height)):
        raise ValueError("Width and height must be positive integers.")
    return "-x", str(width), "-y", str(height)


class Screen:
    """Start on context entry. Use start/attach/stop for a named CLI session."""

    def __init__(self, argv, *, width=80, height=24, cwd=None, env=None, timeout=5.0, name=None):
        if isinstance(argv, (str, bytes)):
            raise TypeError("Pass a list of arguments.")
        self.argv = [os.fspath(arg) for arg in argv]
        self.size = _dimensions(width, height)
        self.cwd = Path(cwd).absolute() if cwd is not None else None
        self.env = dict(env or {})
        self.name = name
        self.timeout = timeout
        self._root = None

    @property
    def root(self):
        return self._root

    @classmethod
    def attach(cls, name, *, timeout=5.0):
        term = cls([], name=name, timeout=timeout)
        term._root = _directory(name, False)
        term._check()
        return term

    @property
    def home(self):
        return self.root / "home"

    @property
    def state_home(self):
        return self.root / "state"

    def _check(self):
        if self.root is None:
            raise RuntimeError("Start the screen first.")
        config = _private(self.root) / "tmux.conf"
        if config.is_symlink() or config.read_text() != _CONFIG:
            raise ValueError("Unrecognized screen directory.")
        socket = self.root / "socket"
        if socket.is_symlink() or (socket.exists() and not stat.S_ISSOCK(socket.lstat().st_mode)):
            raise ValueError("Refusing unexpected tmux socket.")

    def _tmux(self, *args, data=None, start=False):
        self._check()
        env = {
            "HOME": str(self.home),
            "XDG_STATE_HOME": str(self.state_home),
            "TMPDIR": str(self.root / "tmp"),
            "PATH": os.defpath,
            "LANG": "C.UTF-8",
            "TERM": "xterm-256color",
            "COLORTERM": "truecolor",
            "SHELL": "/bin/sh",
        }
        command = ["tmux", "-u", "-S", str(self.root / "socket"), "-f", str(self.root / "tmux.conf")]
        if not start:
            command.append("-N")
        result = subprocess.run(
            [*command, *args],
            cwd=self.root,
            env=env,
            input=data or b"",
            capture_output=True,
            timeout=5,
        )
        if result.returncode:
            # With -N a vanished server cannot be relaunched. A stale
            # socket can be removed together with this private session.
            if args == ("kill-server",) and b"no server running" in result.stderr:
                return ""
            raise RuntimeError(result.stderr.decode(errors="replace").strip() or "tmux failed")
        return result.stdout.decode()

    def start(self):
        if self.root is not None or not self.argv:
            raise ValueError("Start a new screen with an application command.")
        if self.env.keys() & {"HOME", "XDG_STATE_HOME", "TMPDIR", "TMUX", "TMUX_PANE"}:
            raise ValueError("The screen owns the home directories, temporary files and tmux session.")
        self._root = _directory(self.name, True)
        try:
            work = self.root / "work"
            for path in (work, self.home, self.state_home, self.root / "tmp"):
                path.mkdir(mode=0o700)
            (self.root / "tmux.conf").write_text(_CONFIG)
            cwd = self.cwd or work
            if not cwd.is_dir():
                raise ValueError(f"Missing application directory {cwd}")
            program = self.argv[0]
            if "/" in program:
                program = str((self.cwd or Path.cwd()) / program)
            program = shutil.which(program, path=self.env.get("PATH", os.defpath))
            if program is None:
                raise ValueError(f"Cannot execute {self.argv[0]}")
            command = [[program, *self.argv[1:]], str(cwd), self.env]
            (self.root / "command.json").write_text(json.dumps(command))
            self._tmux(
                "new-session",
                "-d",
                "-s",
                "screen",
                *self.size,
                "--",
                sys.executable,
                "-I",
                "-c",
                _LAUNCH,
                start=True,
            )
        except BaseException:
            self.stop()
            raise
        return self

    def stop(self):
        if self.root is None:
            return
        if (self.root / "socket").exists():
            self._tmux("kill-server")
        shutil.rmtree(_private(self.root))
        self._root = None

    def __enter__(self):
        return self.start()

    def __exit__(self, *exc):
        self.stop()

    def send(self, *keys):
        """Send tmux key names, such as Down, C-a and Enter."""
        if not keys or any(not key or ";" in key for key in keys):
            raise ValueError("Pass tmux key names. Use type() for literal punctuation.")
        self._tmux("send-keys", "--", *keys)

    def sequence(self, data: bytes):
        """Send one exact terminal escape sequence, without paste handling."""
        if not isinstance(data, bytes) or not data.startswith(b"\x1b") or len(data) > 256:
            raise ValueError("Use an escape sequence of at most 256 bytes.")
        self._tmux("send-keys", "-H", *(f"{byte:02x}" for byte in data))

    def _text(self, text, *flags):
        if text:
            name = secrets.token_hex(8)
            self._tmux("load-buffer", "-b", name, "-", data=text.encode())
            self._tmux("paste-buffer", "-d", "-r", *flags, "-b", name)

    def type(self, text):
        """Write literal UTF-8 bytes without paste markers."""
        self._text(text)

    def paste(self, text):
        """Use bracketed paste when the application has enabled it."""
        self._text(text, "-p")

    def resize(self, width, height):
        self._tmux("resize-window", *_dimensions(width, height))

    def capture(self, *, ansi=False):
        """Capture just the visible pane, preserving blank rows."""
        return self._tmux("capture-pane", "-pe" if ansi else "-p")

    def _until(self, check, explain, timeout, ansi=False):
        seconds = self.timeout if timeout is None else timeout
        if not math.isfinite(seconds) or seconds < 0:
            raise ValueError("Use a finite nonnegative timeout.")
        end = time.monotonic() + seconds
        while True:
            actual = self.capture(ansi=ansi)
            if check(actual):
                return actual
            left = end - time.monotonic()
            if left <= 0:
                raise AssertionError(explain(actual))
            time.sleep(min(0.025, left))

    def wait_for(self, text, *, timeout=None):
        """Return the first whole screen containing text."""
        return self.wait_until(lambda screen: text in screen, repr(text), timeout=timeout)

    def wait_until(self, predicate, description, *, timeout=None, ansi=False):
        """Wait for a whole-frame condition, even across concurrent redraws."""
        return self._until(
            predicate, lambda actual: f"Expected {description} on screen:\n{actual}", timeout, ansi
        )

    def assert_snapshot(self, path, *, update=False, ansi=False, timeout=None):
        """Compare every row. An opt-in Bazel capture writes only to test outputs."""
        path = Path(path)
        target = snapshots.capture_target(path, update=update)
        if update is True:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(self.capture(ansi=ansi).encode())
            return
        if not path.exists():
            raise AssertionError(
                f"Missing snapshot {path}. Review the screen and use update=True to create it."
            )
        expected = path.read_bytes().decode()
        if target:
            actual = self._settled(timeout, ansi)
            snapshots.record(target, expected, actual)
            return
        self._until(expected.__eq__, lambda actual: snapshots.diff(path, expected, actual), timeout, ansi)

    def _settled(self, timeout, ansi):
        previous, since = None, None

        def stable(screen):
            nonlocal previous, since
            now = time.monotonic()
            if previous != screen:
                previous, since = screen, now
            return now - since >= 0.15

        return self._until(stable, lambda _: "Screen did not settle before capture.", timeout, ansi)

    def png(self, path):
        """Render colors from the live pane. Pillow is optional."""
        from .render import png

        size = self._tmux("display-message", "-p", "#{pane_width} #{pane_height}")
        width, height = map(int, size.split())
        png(path, self._tmux("capture-pane", "-peN"), width, height)
