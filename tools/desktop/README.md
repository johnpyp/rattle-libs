# Native desktop tests

`//tools/desktop:desktop` is a Python test library for an application that
opens a real X11 window. Each context starts a private Xvfb, launches the
provided argument vector directly, waits for one stable visible client,
sets its size and focuses it. The driver reads pixels and sends XTEST events
through the same authenticated Unix connection.

Add the native binary to a `py_test` target's `data`, pass its
`$(rootpath …)` in `args`, and put `//tools/desktop:desktop` in `deps`.
This complete example uses the small [Rune fixture](fixture.rt).

```python
from pathlib import Path
import sys

from tools.desktop import Desktop

program = Path(sys.argv[1]).absolute()
with Desktop([program], width=240, height=128, title="Test Δ") as desk:
    desk.wait_for_title("240x128")
    before = desk.settled()
    desk.type("café 日本")
    desk.wait_for_title("[café 日本]")
    after = desk.wait_until(
        lambda frame: frame.pixel(0, 0) == (255, 63, 98),
        "the typed indicator",
    )
    assert after.changed(before) == 1
    desk.send("C-k", "Enter")
    desk.wait_for_title("entered []")
    desk.click(20, 35)
    desk.wait_for_title("press 20,35 to 20,35")
    desk.resize(320, 192)
    desk.wait_for_title("320x192")
    desk.close_window()
    desk.wait_for_exit()
```

Run `bazelisk test //tools/desktop:desktop_test` for the native input,
snapshot, failure and isolation tests. The host needs Linux,
`/usr/bin/Xvfb` with XTEST and `libpng16.so.16`.

## Choose a stable observation

- `desk.capture()` returns an immutable RGB8 `Capture` of the client
  excluding the pointer sprite. Inspect `size`, `width`, `height`, `rgb`,
  `pixel(x, y)` or `crop(x, y, width, height)`. Compare equal-sized captures
  with `changed(other)` for the count of pixels differing in any channel.
- `wait_until(predicate, description, timeout=…)` checks whole frames.
  Prefer evidence of the requested change, such as an application title
  or an expected color at a known position. Resizing confirms X11 geometry.
  The client can present its updated content later.
- `settled(quiet=0.18)` requires consecutive identical frames over a quiet
  interval. Use it after an application-specific readiness check. A busy
  spinner or blinking insertion caret can keep changing.
- `desk.png(path)` saves the current frame. `frame.png(path)` writes a
  particular observation, and `Capture.load(path)` reads an RGB PNG.
  `desk.assert_snapshot(path)` waits for every pixel to match. On failure
  it reports dimensions or the changed count, bounding rectangle and first
  different RGB pair. Under Bazel, inspect `desktop-<name>-actual.png` and
  `desktop-<name>-diff.png` in the test outputs. Magenta marks differences.
  Use `update=True` only for a deliberate new baseline. It writes a settled
  image atomically. Missing baselines otherwise fail.

## Input

Coordinates are zero-based client pixels. Use `move(x,y)`,
`click(x,y,button=1,count=1)`, `drag(x1,y1,x2,y2)` and
`scroll(x,y,steps=1)`. Positive scroll goes down. Use `park()` to move
outside a window and remove hover state before taking a snapshot. Use `send` for named keys
and chords, including `Down`, `Enter`, `Escape`, `C-k`, `M-Left`, `S-Tab` and
`Super-a`. Literal printable characters go through `type`. For non-US
characters the driver can assign unused keycodes on its private keyboard.
That pool is finite. An invalid sequence fails before the first keystroke.
The [SDL2 X11 repeat check](https://github.com/libsdl-org/SDL/blob/release-2.32.4/src/video/x11/SDL_x11events.c#L149-L170)
can merge distinct presses of the same key within two milliseconds. The
driver uses [XTEST's server-side delay](https://www.x.org/releases/X11R7.6/doc/libXtst/xtestlib.html)
of three milliseconds before each chord, including its first modifier.

Use `desk.drop_files([photo, chart], x, y)` to offer fixture files under
`desk.root / "work"` in a single X11 XDND v5 copy gesture. The driver
serves a URI list on its disposable display. Wait separately for the
application to read and present the files.

## Isolation and limits

A new home, application profile, runtime directory and working directory
are created under a private temporary root. The child receives a small
environment plus explicit fixture options. Pass `cwd` for a controlled
workspace and `env={"XDG_STATE_HOME": path}` to share an explicit temporary
profile with a test server. The caller owns externally supplied directories.

The driver has no attach mode. It validates the process and user owning
the X socket before sending data and checks focus before input. Ambiguous
windows, missing displays, lost focus, early process exit and timeouts
fail the test. A title substring can select one client in a multi-window
application. The default screen is at least 2560 × 1600. Set `screen=(w,h)`
to plan a larger resize, up to 16 megapixels. Use synthetic fixtures only.
The runner isolates the display and profile while the supplied application
still has the test process's filesystem and network permissions.
