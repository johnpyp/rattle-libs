"""Run each client on a disposable Wayland compositor with no inherited session."""

from contextlib import contextmanager
from pathlib import Path
import json
from seat import devices, click, press, input_method, compose
import subprocess
import sys
import tempfile
import time


def wait_for(check, label, timeout=5):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if result := check():
            return result
        time.sleep(0.025)
    raise AssertionError(f"timed out waiting for {label}")


@contextmanager
def child(command, env):
    home = Path(env["HOME"])
    log = home / (Path(command[0]).name + ".log")
    with log.open("wb") as output:
        process = subprocess.Popen(
            command,
            env=env,
            cwd=home,
            stdin=subprocess.DEVNULL,
            stdout=output,
            stderr=subprocess.STDOUT,
        )
        try:
            yield process
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait(timeout=3)
            if sys.exc_info()[0] is not None:
                print(log.read_text(errors="replace")[-3200:])


def environment(home):
    return dict(
        HOME=str(home),
        PATH="/usr/bin:/bin",
        LANG="C.UTF-8",
        XDG_RUNTIME_DIR=str(home),
        XDG_CONFIG_HOME=str(home),
        XDG_CACHE_HOME=str(home),
        XDG_DATA_HOME=str(home),
        XDG_SESSION_TYPE="wayland",
        NO_AT_BRIDGE="1",
        DBUS_SESSION_BUS_ADDRESS=f"unix:path={home}/absent",
        WLR_BACKENDS="headless",
        WLR_HEADLESS_OUTPUTS="1",
        WLR_RENDERER="pixman",
        WLR_LIBINPUT_NO_DEVICES="1",
        LIBGL_ALWAYS_SOFTWARE="1",
        LP_NUM_THREADS="2",
        MESA_SHADER_CACHE_DISABLE="true",
    )


def run_sway(home, probe, watch, scale):
    env = environment(home)
    config = home / "config"
    config.write_text(
        f"output * mode {int(800 * scale)}x{int(480 * scale)} scale {scale}\n"
        "seat seat0 fallback true\nxwayland disable\ndefault_border none\n"
    )

    def command(*args):
        return subprocess.check_output(args, env=env, cwd=home, timeout=4)

    with child(["sway", "-c", str(config)], env) as server:

        def socket(pattern):
            assert server.poll() is None, "Sway terminated"
            return next((p for p in home.glob(pattern) if p.is_socket()), None)

        env["SWAYSOCK"] = str(wait_for(lambda: socket("sway-ipc.*.sock"), "Sway IPC"))
        env["WAYLAND_DISPLAY"] = str(wait_for(lambda: socket("wayland-*"), "Wayland socket"))

        def ipc(*args):
            return json.loads(command("swaymsg", "-s", env["SWAYSOCK"], "-r", *args))

        with devices(home, Path(env["WAYLAND_DISPLAY"])) as seat, child(
            [probe, "sway"], env
        ) as client:

            def phase(name):
                temp = home / "next"
                temp.write_text(name)
                temp.replace(home / "phase")

            def expect(color, x, y, w, h):
                def pixels():
                    assert client.poll() is None, "panel exited"
                    ppm = command("grim", "-s", str(scale), "-t", "ppm", "-")
                    _, dims, depth, data = ppm.split(b"\n", 3)
                    assert depth == b"255"
                    width, height = map(int, dims.split())
                    assert (width, height) == (800 * scale, 480 * scale)

                    def at(a, b):
                        index = (int((b + 0.5) * scale) * width + int((a + 0.5) * scale)) * 3
                        return data[index : index + 3]

                    corners = [(x, y), (x + w - 1, y + h - 1), (x + w // 2, y + h // 2)]
                    outside = [(x - 1, y), (x + w, y), (x, y - 1), (x, y + h)]
                    return all(at(a, b) == color for a, b in corners) and all(
                        at(a, b) != color for a, b in outside if 0 <= a < 800 and 0 <= b < 480
                    )

                wait_for(pixels, f"frame {color.hex()} at {x},{y} {w}x{h}")

            expect(bytes([19, 191, 153]), 10, 6, 772, 48)
            assert ipc("-t", "get_workspaces")[0]["rect"] == dict(
                x=0, y=54, width=800, height=426
            )
            phase("hide")
            wait_for(
                lambda: ipc("-t", "get_workspaces")[0]["rect"]["y"] == 0, "released work area"
            )
            phase("show")
            expect(bytes([19, 191, 153]), 10, 6, 772, 48)
            phase("card")
            expect(bytes([211, 55, 101]), 662, 418, 120, 48)
            phase("resize")
            expect(bytes([211, 55, 101]), 650, 414, 132, 52)
            phase("flip")
            expect(bytes([31, 84, 221]), 666, 414, 120, 48)
            phase("pointer")
            expect(bytes([31, 84, 221]), 28, 26, 120, 48)
            click(seat, 58, 41)

            def received(name, value):
                path = home / name
                return path.exists() and path.read_text() == value

            wait_for(lambda: received("clicked", "30 15"), "logical pointer click")
            press(seat, 30)
            wait_for(lambda: received("text", "a"), "keyboard commit")
            phase("publish")
            wait_for(lambda: (home / "published").exists(), "selection ownership")
            mime = "text/plain;charset=utf-8"
            assert (
                command("wl-paste", "--no-newline", "--type", mime)
                == ("Rune π • " * 24576).encode()
            )
            with child(["wl-copy", "--foreground", "--type", mime, "private clipboard ✓"], env):
                phase("receive")
                wait_for(lambda: (home / "received").exists(), "external clipboard read")
            with input_method(home, Path(env["WAYLAND_DISPLAY"])) as ime:
                compose(ime, phase, wait_for, home)
            phase("regions")
            expect(bytes([97, 71, 201]), 28, 26, 120, 48)
            click(seat, 58, 41)
            click(seat, 80, 41)
            wait_for(lambda: (home / "region-hit").exists(), "inside-region click")
            phase("pass")
            wait_for(lambda: (home / "passive").exists(), "pass-through mode")
            click(seat, 58, 41)
            # This key follows the click on the same seat. Wait until the app
            # processes it to verify pass-through before the next layout.
            press(seat, 48)
            wait_for(lambda: received("text", "b"), "input after pass-through")
            phase("full")
            expect(bytes([237, 201, 20]), 0, 0, 800, 480)
            phase("exit")
            assert client.wait(timeout=3) == 0

        # Run the higher-level Rune application on the same private display.
        if scale == 1:
            with devices(home, Path(env["WAYLAND_DISPLAY"])) as seat, child(
                [watch, "--show"], env
            ) as app:

                def running_pixels():
                    assert app.poll() is None
                    _, _, _, data = command("grim", "-s", "1", "-t", "ppm", "-").split(b"\n", 3)
                    # The small dot at the left changes from slate to mint.
                    return data[(39 * 800 + 241) * 3 : (39 * 800 + 242) * 3]

                wait_for(lambda: running_pixels() == bytes([174, 189, 206]), "idle stopwatch")
                click(seat, 396, 54)
                wait_for(
                    lambda: running_pixels() == bytes([141, 232, 191]), "running stopwatch"
                )
                click(seat, 536, 54)
                assert app.wait(timeout=3) == 0


def run_weston(home, probe):
    env = environment(home)
    socket = "rune-negative"
    with child(
        [
            "weston",
            "--no-config",
            "--backend=headless",
            "--renderer=pixman",
            "--idle-time=0",
            f"--socket={socket}",
        ],
        env,
    ) as server:
        wait_for(lambda: (home / socket).is_socket(), "Weston socket")
        env["WAYLAND_DISPLAY"] = socket
        subprocess.run([probe, "weston"], cwd=home, env=env, timeout=8, check=True)
        assert server.poll() is None


if __name__ == "__main__":
    probe = str(Path(sys.argv[1]).resolve(strict=True))
    with tempfile.TemporaryDirectory(dir="/tmp", prefix="rune-layer-") as root:
        home = Path(root)
        subprocess.run(
            [probe, "no-display"], env=environment(home), cwd=home, timeout=3, check=True
        )
    watch = str(Path(sys.argv[2]).resolve(strict=True))
    for scale in (1, 1.5, 2):
        with tempfile.TemporaryDirectory(dir="/tmp", prefix="rune-layer-") as root:
            run_sway(Path(root), probe, watch, scale)
    if "--sway-only" not in sys.argv:
        with tempfile.TemporaryDirectory(dir="/tmp", prefix="rune-layer-") as root:
            run_weston(Path(root), probe)
