# Rune window host

`Window` owns a native Linux window. `Surface` lets the same application use
an embedded view or a window supplied by its caller. [Rune’s app loop](../README.md#host-an-existing-client)
handles event dispatch, accessibility, painting and presentation.

## Show a pixel buffer

Depend on `//lib/rune/host:rune_host`, `//lib/rune/core:rune_core` and
`@rattle//library/std`. Use `cc_deps = []` on the final binary so Bazel links
the native libraries. This program checks its settings by default. Run with
`--window` to display the blue canvas and copy text when pressing C.

```rattle
#![dialect(Rust)]

use rune_core::Event;
use rune_host::{Surface, Window, WindowOptions};

fn draw(surface: &mut impl Surface) -> Result<(), String> {
    let (w, h) = surface.size();
    if w == 0 || h == 0 {
        return Ok(());
    }
    let mut frame = vec![0u8; w as usize * h as usize * 4];
    for px in frame.chunks_exact_mut(4) {
        px.copy_from_slice(&[39, 88, 190, 255]);
    }
    surface.present(w, h, &frame)
}

fn main() -> Result<(), String> {
    let options = WindowOptions::new("Swatch", 540, 320);
    if !std::env::args().any(|s| s == "--window") {
        assert_eq!((options.width, options.height), (540, 320));
        return Ok(());
    }
    let mut window = Window::open(options)?;
    draw(&mut window)?;
    loop {
        for event in window.events(100)? {
            match event {
                Event::Close => return Ok(()),
                Event::Resize { .. } => draw(&mut window)?,
                Event::KeyDown(key) if key.key == "c" => window.copy("#2758be")?,
                _ => {}
            }
        }
    }
}
```

## Follow desktop sizing

Set `options.ui_scale = rune_host::UiScale::Desktop` before opening a window.
Rune follows the [Settings portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.Settings.html)
preference `org.gnome.desktop.interface.text-scaling-factor`. Updates reflow
the current window. When the setting is unavailable, one UI point takes one
window unit. For explicit zoom, use `UiScale::Fixed(1.25)`. The default for
a bare window is `Fixed(1.0)`.

Use logical points for window sizes, menus, pointer events, drag regions
and the text cursor. The host also accounts for the compositor’s own pixel
density. At 1.25× zoom on a 2× output, a 100-point button takes 125 window
units and paints into 250 pixels. `Window::env().display_scale()` gives
that combined factor. Window positions stay in desktop coordinates.

## Change a few pixels

The host keeps the last uploaded texture. A request to repaint a rectangular
area still passes a complete image. This lets the driver recover after a
resize or a device reset. Once the frame is initialized, `Some((x, y, w, h))`
updates only that rectangle on both backends. Use `None` to present the
retained pixels again or `present` to replace the entire frame.
Coordinates and dimensions for `present_region` are physical pixels.
Events, pointer positions and IME rectangles are logical points. Use
`window.env().scale` to convert between them.

```rattle
#![dialect(Rust)]

use rune_host::Surface;

fn mark(frame: &mut [u8], width: u32, x: u32, y: u32) {
    let i = (y as usize * width as usize + x as usize) * 4;
    frame[i..i + 4].copy_from_slice(&[240, 193, 54, 255]);
}

fn update(surface: &mut impl Surface, frame: &mut [u8]) -> Result<(), String> {
    let (w, h) = surface.size();
    if w >= 8 && h >= 8 && frame.len() == w as usize * h as usize * 4 {
        mark(frame, w, 7, 7);
        surface.present_region(w, h, frame, Some((7, 7, 1, 1)))?;
    }
    Ok(())
}

fn main() {
    let mut frame = [0u8; 8 * 8 * 4];
    mark(&mut frame, 8, 7, 7);
    assert_eq!(&frame[252..], &[240, 193, 54, 255]);
}
```

## Draw a scene

With `Backend::Auto` the host tries a dedicated OpenGL ES 3 context, then
a software texture if graphics initialization fails. `Backend::Accelerated`
requests an ES 3 context explicitly. `Backend::Software` forces the
deterministic software path. Use `window.backend()` to see what opened.

Call `surface.present_list(&scene, width, height, scale, background)?` to
let the [graphics device](../gpu/) draw a Rune display list. On `false`,
render with `scene.render` and call `surface.present` with the result.
The [Rune application loop](../README.md#host-an-existing-client) does
this automatically. Some paint effects use CPU rasterization even with
an accelerated window.

## Native integration

- Open and drive every window on the same UI thread. Drain each window's
  `events`, even when another one owns focus. A timeout of zero polls.
- Text entry uses `Event::Text`. `Preedit` carries transient composition
  and UTF-8 byte positions. Reserve `KeyDown` for navigation and commands.
- A file drop preserves selection order across event batches. If a path
  cannot be represented as UTF-8, the entire selection is discarded. Text
  drops stay literal. The receiving application decides which files to
  open and what data to send to another machine.
- Pass `window.x11_id()` to a [native file dialog](../dialog/README.md)
  on X11. `Surface::origin` supplies its physical screen position for
  accessibility. A compositor may withhold global coordinates.
- Use the optional [Rune activation package](../activation/README.md) for
  desktop launches, explicitly allowed file and URL opens and named global
  shortcuts. These services are off unless the application registers them.

## Drag files on X11

For a file that already exists on the local desktop, add
`.drag_out(|s| Some(DragItem::new().file(&s.export)))` to its element.
Use a local absolute path. The receiving application reads the file. To
offer the actual data instead, use `.text(text)` or `.png(encoded)`.
A URL can be offered with `.url(link)`. Use the application loop or
forward `Effect::DragOut` to `window.drag_out` while the left button is
still down. Keep dispatching events until `Event::DragFinished(outcome)`.
Drag data uses the XDND selection, independent of the clipboard.

For an inbound preview, opt in with `window.file_hover(true)?`.
`Event::DragFiles` carries window coordinates and local paths from the
source's URI list. `Event::DragLeave` clears the preview. Always wait for
`Event::DropFiles` and validate that final selection before opening files.
A source can decline the preview and still allow the drop.

The [XDND test](tests/xdnd.py) exercises an independent Xvfb peer,
including hover, cancellation, rejection, ordered URIs and a large
incremental text transfer.

Run `bazelisk test //lib/rune/host:all --test_output=errors`. The
[Linux probe](tests/linux.py) checks SDL’s dummy driver and a private Xvfb
server, including clipboard transfers and XTest input.

The [Wayland probe](tests/wayland.py) uses headless Weston and
`wayland-info` at 1× and 2× scale. It checks resize events, pixel readback
after full and partial uploads, and independent OpenGL ES contexts using
software rendering. The headless compositor provides no input seat for
clipboard or input tests.
Both probes create disposable displays and avoid the user's session bus.

## Caveats / Unsupported

- The Linux host uses the [SDL 2.26+ ABI](https://wiki.libsdl.org/SDL2/FrontPage).
  Native X11 IDs target the 64-bit Linux ABI. Wayland window tokens for
  cross-process parenting require a separate xdg-foreign exporter.
- Preview and drag-out use X11, XCB and XDND v3–5. Data transfer is
  copy-only, up to 16 MiB per offer. Only the destination, its direct
  children and its verified proxy can request data. A drag expires after
  two idle minutes, with 30 seconds to finish a transfer after dropping.
  Preview reads a direct URI list up to
  1 MiB and 4,096 paths. Promised files, custom MIME types, drag images,
  and native Wayland drag-out are unavailable. SDL handles ordinary file
  drops on both backends.
- RGBA8 input is tightly packed, top to bottom. There is no HDR or arbitrary
  per-row padding. GPU readback via `capture()` can block.
- `GTK_THEME` and `COLOR_SCHEME` supply initial dark-mode hints. Set
  `WindowOptions.dark` when the app owns the theme.
- [Pixel arithmetic](../../media/pixels/README.md) has checked contracts.
  Native event delivery and the SDL boundary are exercised by tests.
