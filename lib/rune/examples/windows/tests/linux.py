"""Use only a throwaway X server and the host's anonymous Weston fixture."""

import ctypes as c
import os
from pathlib import Path
import select
import subprocess
import sys
from tempfile import TemporaryDirectory


def bind(lib, name, result, *args):
    fn = getattr(lib, name)
    fn.argtypes, fn.restype = args, result
    return fn


def send(first, second):
    x = c.CDLL("libX11.so.6")
    xtest = c.CDLL("libXtst.so.6")
    ptr, xid, num = c.c_void_p, c.c_ulong, c.c_int
    display = bind(x, "XOpenDisplay", ptr, c.c_char_p)(None)
    assert display
    key = bind(xtest, "XTestFakeKeyEvent", num, ptr, num, num, xid)
    focus = bind(x, "XSetInputFocus", num, ptr, xid, num, xid)
    scan = bind(x, "XKeysymToKeycode", c.c_ubyte, ptr, xid)
    try:
        for window, letter in ((second, "b"), (first, "a")):
            focus(display, window, 1, 0)
            code = scan(display, ord(letter))
            assert code and key(display, code, 1, 50) and key(display, code, 0, 0)
        bind(x, "XSync", num, ptr, num)(display, 0)
    finally:
        bind(x, "XCloseDisplay", num, ptr)(display)


def x11(probe):
    assert os.environ["DISPLAY"].startswith(":") and "WAYLAND_DISPLAY" not in os.environ
    assert os.environ["RUNE_PRIVATE_X11"] == "1"
    with subprocess.Popen([probe, "x11"], stdout=subprocess.PIPE, text=True) as client:
        try:
            assert select.select([client.stdout], [], [], 10)[0], "window startup timeout"
            fields = client.stdout.readline().split()
            assert len(fields) == 3 and fields[0] == "windows", fields
            send(*map(int, fields[1:]))
            result, _ = client.communicate(timeout=12)
            assert client.returncode == 0 and "both windows" in result, result
            print(result)
        finally:
            if client.poll() is None:
                client.kill()


def main(probe, wayland):
    with TemporaryDirectory() as home:
        env = {
            "HOME": home, "PATH": "/usr/bin:/bin", "XDG_RUNTIME_DIR": home,
            "LANG": "C.UTF-8", "NO_AT_BRIDGE": "1", "LIBGL_ALWAYS_SOFTWARE": "1",
            "LP_NUM_THREADS": "2", "SDL_AUDIODRIVER": "dummy",
            "MESA_SHADER_CACHE_DISABLE": "true",
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={home}/no-bus",
        }
        subprocess.run(
            ["/usr/bin/xvfb-run", "-a", "--server-args=-screen 0 1024x768x24 -nolisten tcp",
             "/usr/bin/python3", __file__, probe, "isolated"],
            env={**env, "SDL_VIDEODRIVER": "x11", "RUNE_PRIVATE_X11": "1"},
            timeout=25, check=True,
        )
        subprocess.run(["/usr/bin/python3", wayland, probe], env=env, timeout=28, check=True)


if __name__ == "__main__":
    if sys.argv[2] == "isolated":
        x11(sys.argv[1])
    else:
        main(*(str(Path(arg).resolve(strict=True)) for arg in sys.argv[1:]))
