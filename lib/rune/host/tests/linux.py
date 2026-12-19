"""Native frame and input checks. Run only on disposable displays."""

import ctypes as c
import os
from pathlib import Path
import select
import subprocess
import sys
from tempfile import TemporaryDirectory
from time import monotonic


def bind(lib, name, result, *args):
    fn = getattr(lib, name)
    fn.restype, fn.argtypes = result, args
    return fn


class ClientMessage(c.Structure):
    _fields_ = [
        ("type", c.c_int), ("serial", c.c_ulong), ("send_event", c.c_int),
        ("display", c.c_void_p), ("window", c.c_ulong), ("message_type", c.c_ulong),
        ("format", c.c_int), ("data", c.c_long * 5),
    ]


class XEvent(c.Union):
    _fields_ = [("client", ClientMessage), ("pad", c.c_long * 24)]


def check_drag(x, display, window, move, click, left, top):
    """Watch the private root window for SDL's request to move the client."""
    ptr, xid, num = c.c_void_p, c.c_ulong, c.c_int
    root = bind(x, "XDefaultRootWindow", xid, ptr)(display)
    moveresize = bind(x, "XInternAtom", xid, ptr, c.c_char_p, num)(
        display, b"_NET_WM_MOVERESIZE", 0)
    bind(x, "XSelectInput", num, ptr, xid, c.c_long)(display, root, 1 << 19)  # SubstructureNotify
    assert move(display, 0, left + 16, top + 6, 0)
    # SDL suppresses clicks while the client is gaining focus.
    sync = bind(x, "XSync", num, ptr, num)
    sync(display, 0)
    assert click(display, 1, 1, 140)
    assert click(display, 1, 0, 20)
    sync(display, 0)

    fd = bind(x, "XConnectionNumber", num, ptr)(display)
    check = bind(x, "XCheckTypedEvent", num, ptr, num, c.POINTER(XEvent))
    event = XEvent()
    deadline = monotonic() + 2
    while not check(display, 33, c.byref(event)):  # ClientMessage
        remaining = deadline - monotonic()
        assert remaining > 0 and select.select([fd], [], [], remaining)[0], "No drag request"
    request = event.client
    assert (request.window, request.message_type, request.format) == (window, moveresize, 32)
    assert request.data[2] == 8, request.data[:]  # _NET_WM_MOVERESIZE_MOVE


def send(window, left, top):
    ptr, xid, num = c.c_void_p, c.c_ulong, c.c_int
    x = c.CDLL("libX11.so.6")
    test = c.CDLL("libXtst.so.6")
    display = bind(x, "XOpenDisplay", ptr, c.c_char_p)(None)
    assert display
    key = bind(test, "XTestFakeKeyEvent", num, ptr, num, num, xid)
    click = bind(test, "XTestFakeButtonEvent", num, ptr, num, num, xid)
    move = bind(test, "XTestFakeMotionEvent", num, ptr, num, num, num, xid)
    scan = bind(x, "XKeysymToKeycode", c.c_ubyte, ptr, xid)
    try:
        bind(x, "XSetInputFocus", num, ptr, xid, num, xid)(display, window, 1, 0)
        bind(x, "XResizeWindow", num, ptr, xid, num, num)(display, window, 144, 68)
        check_drag(x, display, window, move, click, left, top)
        # The updated titlebar strip excludes this point. Its click must reach Rune.
        assert move(display, 0, left + 16, top + 22, 0)
        bind(x, "XSync", num, ptr, num)(display, 0)
        for button in (1, 4):
            assert click(display, button, 1, 120 if button == 1 else 0)
            assert click(display, button, 0, 0)
        ctrl = 0xFFE3
        for symbol, down in ((97, 1), (97, 0), (ctrl, 1), (98, 1), (98, 0), (ctrl, 0)):
            assert key(display, scan(display, symbol), down, 0)
        bind(x, "XSync", num, ptr, num)(display, 0)
    finally:
        bind(x, "XCloseDisplay", num, ptr)(display)


def x11(probe):
    with subprocess.Popen([probe, "x11"], stdout=subprocess.PIPE, text=True) as window:
        try:
            assert select.select([window.stdout], [], [], 12)[0], "No startup message"
            fields = window.stdout.readline().split()
            assert len(fields) == 4 and fields[0] == "window", fields
            send(*map(int, fields[1:]))
            out, _ = window.communicate(timeout=12)
            assert window.returncode == 0 and "presented with" in out, out
            print(out)
        finally:
            if window.poll() is None:
                window.kill()


def main(probe):
    with TemporaryDirectory() as home:
        env = {"HOME": home, "PATH": "/usr/bin:/bin", "XDG_RUNTIME_DIR": home,
               "LANG": "C.UTF-8", "NO_AT_BRIDGE": "1", "LIBGL_ALWAYS_SOFTWARE": "1",
               "LP_NUM_THREADS": "2", "SDL_AUDIODRIVER": "dummy",
               "MESA_SHADER_CACHE_DISABLE": "true",
               "DBUS_SESSION_BUS_ADDRESS": f"unix:path={home}/no-session"}
        subprocess.run([probe, "dummy"], env={**env, "SDL_VIDEODRIVER": "dummy"},
                       check=True, timeout=15)
        subprocess.run(
            ["dbus-run-session", "--", probe, "settings"],
            env={**env, "SDL_VIDEODRIVER": "dummy", "RUNE_TEST_PRIVATE_BUS": "1"},
            check=True, timeout=10,
        )
        # The probe closes its last X11 client, then immediately reinitializes
        # SDL. Keep the display alive across that gap like a desktop session.
        subprocess.run(
            ["/usr/bin/xvfb-run", "-a", "--server-args=-screen 0 1024x768x24 -nolisten tcp -noreset",
             "/usr/bin/python3", __file__, probe, "isolated"],
            env={**env, "SDL_VIDEODRIVER": "x11", "RUNE_TEST_PRIVATE_X11": "1"},
            timeout=35, check=True,
        )


if __name__ == "__main__":
    if len(sys.argv) == 2:
        main(str(Path(sys.argv[1]).resolve(strict=True)))
    else:
        assert sys.argv[2] == "isolated" and os.environ.get("RUNE_TEST_PRIVATE_X11") == "1"
        assert os.environ["DISPLAY"].startswith(":") and "WAYLAND_DISPLAY" not in os.environ
        x11(sys.argv[1])
