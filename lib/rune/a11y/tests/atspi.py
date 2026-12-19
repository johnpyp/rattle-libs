"""Shared test support for a fresh Xvfb, session bus and AT-SPI registry."""

import ast
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time


ROOT = "/org/a11y/atspi/accessible/root"
CACHE = "/org/a11y/atspi/cache"
API = "org.a11y.atspi."
REGISTRY = API + "Registry"
PROPERTIES = "org.freedesktop.DBus.Properties."


def isolated(test):
    """Run a test with absolute binary paths on a private desktop."""
    if sys.argv[-1] == "--isolated":
        if not (
            os.environ.get("RUNE_A11Y_TEST_ISOLATED") == "1"
            and os.environ.get("DISPLAY", "").startswith(":")
            and os.environ.get("DBUS_SESSION_BUS_ADDRESS", "").startswith("unix:")
        ):
            raise RuntimeError("AT-SPI tests require a private display and session bus.")
        test(*(Path(arg) for arg in sys.argv[1:-1]))
        return

    # Pass an allowlist from scratch. In particular, never inherit DISPLAY,
    # XAUTHORITY, an XDG runtime directory, or a session or accessibility bus.
    # Bazel owns TEST_TMPDIR. Let it clean this up after the X server and
    # its graphics drivers have finished their asynchronous shutdown.
    home = tempfile.mkdtemp(dir=os.environ["TEST_TMPDIR"])
    env = dict(
        PATH="/usr/bin:/bin",
        # Bazel starts the test in its runfiles workspace. Reuse only that
        # import root when the isolated process loads the test modules.
        PYTHONPATH=os.getcwd(),
        HOME=home,
        XDG_RUNTIME_DIR=home,
        XDG_CACHE_HOME=home,
        XDG_CONFIG_HOME=home,
        GSETTINGS_BACKEND="memory",
        NO_AT_BRIDGE="1",
        LANG="C.UTF-8",
        SDL_VIDEODRIVER="x11",
        SDL_RENDER_DRIVER="software",
        MESA_SHADER_CACHE_DISABLE="true",
        LIBGL_ALWAYS_SOFTWARE="1",
        LP_NUM_THREADS="2",
        RUNE_A11Y_TEST_ISOLATED="1",
    )
    command = [
        "xvfb-run", "-a", "-s", "-screen 0 1280x900x24 -nolisten tcp",
        "dbus-run-session", "--", sys.executable, str(Path(sys.argv[0]).absolute()),
        *(str(Path(arg).absolute()) for arg in sys.argv[1:]), "--isolated",
    ]
    subprocess.run(command, env=env, timeout=40, check=True)


def status(method, *args):
    return subprocess.check_output([
        "gdbus", "call", "--session", "-d", "org.a11y.Bus", "-o", "/org/a11y/bus",
        "-m", method, *args,
    ], text=True, timeout=4).strip()


def enable(value):
    status(PROPERTIES + "Set", "org.a11y.Status", "IsEnabled", "<true>" if value else "<false>")


def eventually(probe, timeout=5, *, description=None):
    deadline = time.monotonic() + timeout
    while True:
        result = probe()
        if result:
            return result
        if time.monotonic() > deadline:
            waiting_for = description or probe.__qualname__
            raise AssertionError(f"timeout waiting for {waiting_for}, last result {result!r}")
        time.sleep(0.03)


class Atspi:
    def __init__(self):
        self.address = ast.literal_eval(status("org.a11y.Bus.GetAddress"))[0]
        assert self.address.startswith("unix:")
        self.name = None

    def bus(self, operation, path, api, member, *args, reject=False, target=None):
        command = [
            "busctl", "--address=" + self.address, "--json=short", "--", operation,
            target or self.name, path, API + api, member, *(str(a) for a in args),
        ]
        p = subprocess.run(command, text=True, timeout=4, capture_output=True)
        if reject:
            assert p.returncode != 0 and p.stderr, (command, p)
            return
        assert p.returncode == 0, (command, p.stderr)
        if not p.stdout:
            return
        return json.loads(p.stdout)["data"]

    def call(self, path, member, *args, **opts):
        return self.bus("call", path, *member.split("."), *args, **opts)

    def get(self, path, property):
        return self.bus("get-property", path, *property.split("."))

    def children(self):
        return self.call(ROOT, "Accessible.GetChildren", target=REGISTRY)[0]

    def attach(self):
        children = eventually(self.children)
        assert len(children) == 1 and children[0][1] == ROOT, children
        self.name = children[0][0]

    def items(self):
        return self.call(CACHE, "Cache.GetItems")[0]
