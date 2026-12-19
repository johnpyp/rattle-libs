"""Run GTK exclusively on a private Xvfb display with no portal service."""

import ctypes as c
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time


def isolated():
    # xvfb-run can return before its graphics drivers finish shutting down.
    # Let Bazel remove the private home after it reaps the test processes.
    home = tempfile.mkdtemp(dir=os.environ["TEST_TMPDIR"])
    # The full Bazel sandbox path can exceed the Unix socket name limit.
    with tempfile.TemporaryDirectory() as runtime:
        root = Path(home)
        (root / "notes.TxT").write_text("Sample")
        config = root / "session.conf"
        config.write_text(f"""<busconfig>
          <type>session</type>
          <listen>unix:tmpdir={runtime}</listen>
          <auth>EXTERNAL</auth>
          <policy context="default">
            <allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/>
          </policy>
        </busconfig>""")
        env = {
            "HOME": home,
            "PATH": "/usr/bin:/bin",
            "XDG_RUNTIME_DIR": runtime,
            "RUNE_TEST_PRIVATE_BUS": "1",
            "GSETTINGS_BACKEND": "memory",
            "NO_AT_BRIDGE": "1",
            "LIBGL_ALWAYS_SOFTWARE": "1",
            "LP_NUM_THREADS": "2",
            "MESA_SHADER_CACHE_DISABLE": "true",
            "LANG": "C.UTF-8",
        }
        subprocess.run(
            ["/usr/bin/xvfb-run", "-a", "/usr/bin/dbus-run-session",
             "--config-file=" + str(config), "--", "/usr/bin/python3", __file__,
             str(Path(sys.argv[1]).resolve()), "isolated"],
            env=env, timeout=35, check=True,
        )


if __name__ == "__main__" and len(sys.argv) == 2:
    isolated()
    sys.exit(0)

assert os.environ["RUNE_TEST_PRIVATE_BUS"] == "1"
assert os.environ["DISPLAY"].startswith(":")
assert os.environ["DBUS_SESSION_BUS_ADDRESS"].startswith("unix:")
X = c.CDLL("libX11.so.6")
TEST = c.CDLL("libXtst.so.6")
Ptr = c.c_void_p
Window = c.c_ulong
Number = c.c_int
String = c.c_char_p


def bind(lib, name, result, *args):
    function = getattr(lib, name)
    function.argtypes = args
    function.restype = result
    return function


display = bind(X, "XOpenDisplay", Ptr, String)(None)
assert display
root = bind(X, "XDefaultRootWindow", Window, Ptr)(display)
create = bind(X, "XCreateSimpleWindow", Window, Ptr, Window, Number, Number, Number,
              Number, Number, Window, Window)
show = bind(X, "XMapWindow", Number, Ptr, Window)
sync = bind(X, "XSync", Number, Ptr, Number)
children = bind(X, "XQueryTree", Number, Ptr, Window, Ptr, Ptr, Ptr, Ptr)
title = bind(X, "XFetchName", Number, Ptr, Window, Ptr)
parent_of = bind(X, "XGetTransientForHint", Number, Ptr, Window, Ptr)
free = bind(X, "XFree", Number, Ptr)
activate = bind(X, "XSetInputFocus", Number, Ptr, Window, Number, Window)
keycode = bind(X, "XKeysymToKeycode", c.c_ubyte, Ptr, Window)
send = bind(TEST, "XTestFakeKeyEvent", Number, Ptr, Number, Number, Window)


def until_window(proc, label):
    start = time.monotonic()
    names = []
    while time.monotonic() - start < 5:
        if proc.poll() is not None:
            raise AssertionError((label, proc.returncode, *proc.communicate()))
        owner, base, size = Window(), Window(), c.c_uint()
        items = c.POINTER(Window)()
        children(display, root, c.byref(base), c.byref(owner), c.byref(items), c.byref(size))
        names = []
        try:
            for index in range(size.value):
                window = items[index]
                raw = String()
                if title(display, window, c.byref(raw)):
                    name = raw.value
                    free(raw)
                    names.append(name)
                    if name == label:
                        return window
        finally:
            if items:
                free(items)
        time.sleep(0.03)
    raise AssertionError((label, names))


def key(symbol):
    code = keycode(display, symbol)
    assert code
    send(display, code, 1, 0)
    send(display, code, 0, 0)
    sync(display, 0)


def run():
    for name, overrides in [
        ("portal-only", {}),
        ("unavailable", {"FLATPAK_ID": "test"}),
        ("unavailable", {"SNAP": "/test"}),
        ("unavailable", {"WAYLAND_DISPLAY": "not-an-x11-session"}),
        ("unavailable", {"GTK_USE_PORTAL": "1"}),
    ]:
        result = subprocess.run([sys.argv[1], name], timeout=4, check=True,
                                capture_output=True, env={**os.environ, **overrides})
        assert result.stdout.strip() == b"error Unavailable", result
    stale = subprocess.run([sys.argv[1], "parent-lost"], timeout=4, check=True,
                           capture_output=True)
    assert stale.stdout.strip() == b"error Disconnected", stale
    owners = [create(display, root, i * 200, 10, 180, 120, 0, 0, 0) for i in range(2)]
    for owner in owners:
        show(display, owner)
    sync(display, 0)
    env = {**os.environ, "RUNE_FIRST": str(owners[0]), "RUNE_SECOND": str(owners[1])}
    proc = subprocess.Popen([sys.argv[1], "windows"], env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True)
    try:
        windows = [until_window(proc, name) for name in [b"Open notes", b"Save notes"]]
        for window, owner in zip(windows, owners):
            hint = Window()
            assert parent_of(display, window, c.byref(hint)), (window, owner)
            assert hint.value == owner, (window, hint.value, owner)
        time.sleep(0.3)
        activate(display, windows[0], 2, 0)
        key(0xFF1B)  # Escape cancels only the Open picker.
        time.sleep(0.12)
        activate(display, windows[1], 2, 0)
        key(0xFF0D)  # Return accepts the suggested save name.
        out, err = proc.communicate(timeout=6)
        assert proc.returncode == 0, (proc.returncode, out, err)
        expected = Path.home() / "draft.txt"
        assert out.splitlines() == [f"selected {expected}", "cancelled"], (out, err)
        assert not expected.exists()
    finally:
        if proc.poll() is None:
            proc.kill()
            out, err = proc.communicate()
            print(out, err, file=sys.stderr)
    # Enter a real file in the private directory using the normal chooser.
    proc = subprocess.Popen([sys.argv[1], "attach"], stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True)
    try:
        opened = until_window(proc, b"attach")
        time.sleep(0.3)
        activate(display, opened, 2, 0)
        ctrl = keycode(display, 0xFFE3)
        shift = keycode(display, 0xFFE1)
        send(display, ctrl, 1, 0)
        key(ord("l"))
        send(display, ctrl, 0, 0)
        time.sleep(0.1)
        for letter in "notes.TxT":
            if letter.isupper():
                send(display, shift, 1, 0)
            key(ord(letter.lower()))
            if letter.isupper():
                send(display, shift, 0, 0)
        time.sleep(0.1)
        key(0xFF0D)
        out, err = proc.communicate(timeout=5)
        assert proc.returncode == 0 and out.strip() == f"selected {Path.home() / 'notes.TxT'}", (out, err)
    finally:
        if proc.poll() is None:
            proc.kill()
            out, err = proc.communicate()
            print(out, err, file=sys.stderr)

    proc = subprocess.Popen([sys.argv[1], "cancel"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    try:
        until_window(proc, b"cancel")
        assert proc.communicate(input=b"cancel\n", timeout=4)[0].strip() == b"cancelled"
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait()


if __name__ == "__main__":
    run()
