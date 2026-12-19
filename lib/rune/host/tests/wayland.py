"""Exercise native Wayland windows on disposable, seatless Weston outputs."""

from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import time


def run(probe, runtime, scale):
    # Use a short 0700 directory for the Unix socket. Never inherit a display,
    # compositor, bus, login session or user configuration from the test host.
    env = dict(
        PATH="/usr/bin:/bin",
        HOME=runtime,
        XDG_RUNTIME_DIR=runtime,
        XDG_CONFIG_HOME=runtime,
        XDG_CACHE_HOME=runtime,
        XDG_SESSION_TYPE="wayland",
        DBUS_SESSION_BUS_ADDRESS=f"unix:path={runtime}/no-session",
        LANG="C.UTF-8",
        NO_AT_BRIDGE="1",
        SDL_VIDEODRIVER="wayland",
        SDL_AUDIODRIVER="dummy",
        SDL_VIDEO_WAYLAND_ALLOW_LIBDECOR="0",
        LIBGL_ALWAYS_SOFTWARE="1",
        LP_NUM_THREADS="2",
        MESA_SHADER_CACHE_DISABLE="true",
    )
    socket = "rune-test"
    command = [
        "weston", "--no-config", "--backend=headless", "--renderer=pixman",
        "--idle-time=0", "--width=1024", "--height=768",
        f"--scale={scale}", f"--socket={socket}",
    ]
    server = subprocess.Popen(command, env=env, cwd=runtime)
    try:
        deadline = time.monotonic() + 5
        while not (Path(runtime) / socket).is_socket():
            if server.poll() is not None:
                raise RuntimeError(f"Weston exited at startup with status {server.returncode}")
            if time.monotonic() >= deadline:
                raise TimeoutError("Weston did not publish its private socket")
            time.sleep(0.02)

        env["WAYLAND_DISPLAY"] = socket
        info = subprocess.check_output(
            ["wayland-info"], text=True, env=env, cwd=runtime, timeout=4,
        )
        assert "interface: 'wl_compositor'" in info and "interface: 'xdg_wm_base'" in info
        assert "interface: 'wl_seat'" not in info, "expected a headless output without a seat"
        subprocess.run(
            [probe, f"weston-{scale}x"], env=env, cwd=runtime, timeout=12, check=True,
        )
        assert server.poll() is None, "Weston exited while the window was active"
    finally:
        if server.poll() is None:
            server.terminate()
        try:
            server.wait(timeout=3)
        except subprocess.TimeoutExpired:
            server.kill()
            server.wait()
            raise


if __name__ == "__main__":
    probe = str(Path(sys.argv[1]).resolve(strict=True))
    for scale in (1, 2):
        with TemporaryDirectory(dir="/tmp", prefix="rune-wayland-") as runtime:
            run(probe, runtime, scale)
