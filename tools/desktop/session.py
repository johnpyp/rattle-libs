"""Own an isolated test profile, a private display server and one application."""

import os
from pathlib import Path
import select
import signal
import subprocess
import tempfile

from . import x11


def _terminate(process):
    if process is None:
        return
    try:
        os.killpg(process.pid, signal.SIGTERM)
        try:
            process.wait(timeout=1)
        except subprocess.TimeoutExpired:
            pass
        # The application may have stopped ahead of its child processes.
        os.killpg(process.pid, signal.SIGKILL)
    except ProcessLookupError:
        pass
    process.wait(timeout=3)


def _fixture(path):
    target = Path(path).resolve()
    roots = [Path("/tmp"), Path(tempfile.gettempdir())]
    if "TEST_TMPDIR" in os.environ:
        roots.append(Path(os.environ["TEST_TMPDIR"]))
    if not any(root.resolve() in target.parents for root in roots):
        raise ValueError("Use a disposable XDG_STATE_HOME under the test temporary directory.")
    return target


class Session:
    def __init__(self, argv, cwd, env):
        if isinstance(argv, (str, bytes)):
            raise TypeError("Pass a list of arguments.")
        self.argv = [os.fspath(arg) for arg in argv]
        if not self.argv or not self.argv[0]:
            raise ValueError("Pass the executable as the first argument.")
        self.cwd = Path(cwd).absolute() if cwd else None
        self.env = dict(env or {})
        self.root = self.display = self.app = self.server = None
        self.temp = None

    @property
    def home(self):
        return self.root / "home"

    @property
    def state_home(self):
        return _fixture(self.env["XDG_STATE_HOME"]) if "XDG_STATE_HOME" in self.env else self.root / "state"

    def _environment(self):
        runtime = self.root / "runtime"
        work = self.root / "work"
        tmp = self.root / "tmp"
        for directory in (self.home, runtime, work, tmp):
            directory.mkdir(mode=0o700)
        if self.env.keys() & {
            "HOME",
            "DISPLAY",
            "XAUTHORITY",
            "WAYLAND_DISPLAY",
            "WAYLAND_SOCKET",
            "SDL_VIDEODRIVER",
            "GDK_BACKEND",
            "QT_QPA_PLATFORM",
            "TMPDIR",
            "SESSION_MANAGER",
            "DBUS_SESSION_BUS_ADDRESS",
        } or any(key.startswith("XDG_") for key in self.env.keys() - {"XDG_STATE_HOME"}):
            raise ValueError("The driver owns the display, desktop environment and home directory.")
        self.state_home.mkdir(mode=0o700, parents=True, exist_ok=True)
        return {
            "PATH": "/usr/bin:/bin",
            "HOME": str(self.home),
            "TMPDIR": str(tmp),
            "XDG_RUNTIME_DIR": str(runtime),
            "LC_ALL": "C.UTF-8",
            "TZ": "UTC",
            "NO_AT_BRIDGE": "1",
            "LIBGL_ALWAYS_SOFTWARE": "1",
            "LP_NUM_THREADS": "2",
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={runtime}/no-session",
            "SDL_AUDIODRIVER": "dummy",
            "SDL_VIDEODRIVER": "x11",
            "GDK_BACKEND": "x11",
            "QT_QPA_PLATFORM": "xcb",
        }

    def _spawn(self, argv, cwd, env, log, fds=()):
        with (self.root / log).open("wb") as output:
            return subprocess.Popen(
                argv,
                cwd=cwd,
                env=env,
                pass_fds=fds,
                start_new_session=True,
                stdin=subprocess.DEVNULL,
                stdout=output,
                stderr=subprocess.STDOUT,
            )

    def _start_display(self, width, height, env, timeout):
        auth = self.root / "authority"
        cookie = x11.authority(auth)
        read, write = os.pipe()
        with os.fdopen(read, "rb") as ready:
            try:
                self.server = self._spawn(
                    [
                        "/usr/bin/Xvfb",
                        "-displayfd",
                        str(write),
                        "-auth",
                        auth,
                        "-screen",
                        "0",
                        f"{width}x{height}x24",
                        "-dpi",
                        "96",
                        "-nolisten",
                        "tcp",
                        "-noreset",
                    ],
                    self.root,
                    env,
                    "xvfb.log",
                    (write,),
                )
            finally:
                os.close(write)
            if not select.select([ready], [], [], timeout)[0]:
                raise RuntimeError("Xvfb did not report a display before the startup deadline.")
            line = ready.readline(32).strip()
            if not line.isdigit():
                raise RuntimeError(f"Xvfb startup failed. {self.log('xvfb.log')}")
            number = int(line)
        self.display = x11.Display(self.server, number, cookie, timeout)
        env.update(DISPLAY=f":{number}", XAUTHORITY=str(auth))

    def start(self, screen, timeout):
        if self.root:
            raise RuntimeError("A desktop session is already running.")
        self.temp = tempfile.TemporaryDirectory(prefix="rattle-desktop-")
        self.root = Path(self.temp.name)
        try:
            env = self._environment()
            self._start_display(*screen, env, timeout)
            argv = list(self.argv)
            if "/" in argv[0]:
                argv[0] = str((self.cwd or Path.cwd()) / argv[0])
            env.update(self.env)
            env["XDG_STATE_HOME"] = str(self.state_home)
            self.app = self._spawn(argv, self.cwd or self.root / "work", env, "app.log")
        except BaseException:
            self.stop()
            raise

    def log(self, name="app.log"):
        with (self.root / name).open("rb") as stream:
            stream.seek(max(0, os.fstat(stream.fileno()).st_size - 4096))
            return stream.read().decode(errors="replace").strip()

    def check(self):
        if self.root is None:
            raise RuntimeError("Start the desktop session first.")
        if self.server.poll() is not None:
            raise RuntimeError(f"Xvfb exited with {self.server.returncode}. {self.log('xvfb.log')}")
        if self.app.poll() is not None:
            raise RuntimeError(f"Application exited with {self.app.returncode}. {self.log()}")

    def stop(self):
        if self.root is None:
            return
        try:
            _terminate(self.app)
        finally:
            if self.display:
                self.display.close()
            _terminate(self.server)
            self.temp.cleanup()
            self.root = self.app = self.display = self.server = self.temp = None
