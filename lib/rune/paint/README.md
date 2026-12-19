# Rune paint

Record commands in logical points. Render into a physical pixel buffer without opening a window.

```rattle
#![dialect(Rust)]

use rune_paint::{Color, DisplayList, Error, Rect};

fn badge() -> Result<Vec<u8>, Error> {
    let mut list = DisplayList::new();
    let bounds = Rect::new(2., 2., 60., 28.);
    list.rect(bounds, 8., Color::srgb(0x2145c1));
    list.border(bounds, 8., 1., Color::WHITE);
    list.render(128, 64, 2., Color::TRANSPARENT)?.png()
}

fn main() {
    let png = badge().unwrap();
    assert!(png.starts_with(b"\x89PNG"));
}
```

Use `//lib/rune/paint:rune_paint` and set `cc_deps = []` on a final Rattle binary or test to link [Rune text](../text). The display list owns its commands, including retained text layouts and shared immutable images. Pair each clip, transform or isolated layer with its matching pop. Layer opacity applies once after its children are composited.

`FrameRgba.rgba` contains tightly packed straight-alpha sRGB RGBA8 rows, starting at the top. Drawing uses premultiplied sRGB internally. Image placement, crop and source-point helpers follow Rune’s `SurfaceFit` and `SurfacePlace` conventions. The [MIT license](../LICENSE) covers the adapted placement code and tests.

## Repaint changes

For a changing scene, keep one `CpuPainter` per target and call `render_ref` each frame. The painter compares command inputs and reuses unchanged geometry. It clears the affected rectangles and replays all overlapping content in order, including the background. It commits the patches only after the entire render succeeds. Call `forget()` if the target loses its contents.

- `statistics()` describes raster work before presentation. `Repaint::Reused` skips drawing completely. `Partial` counts the conservative physical pixel area that was redrawn.
- `damage()` returns the exact bounding rectangle of pixels that differ from the last successful frame. It can be `None` after a partial redraw if an opaque foreground covered the change.
- `last_frame()` returns the complete frame. [Rune GPU](../gpu) can upload the changed region or draw the same display list directly.

Run `bazelisk run //lib/rune/paint:retained` for a [headless status-light benchmark](examples/retained.rt). It compares each output against a fresh render before timing the two paths on prebuilt lists. Timings exclude presentation and depend on the machine, build mode and affected area.

Custom compositors can walk `DisplayList.commands` and use `tiles::Rasterizer`
for clipped A8 path coverage and premultiplied RGBA8 shadows. Tiles use physical
pixels. Shadow bounds include blur padding and can begin outside the frame.

## Draw a thumbnail

Wrap a changing buffer with `Image::from_rgba` to keep only the supplied level.
For static images use `Image::from_frame` off the UI thread, or let the
[image cache](../image) handle decoding. The mip builder averages area in
premultiplied linear light, including odd edge pixels. Both painters select
the coarsest level covering the transformed destination and visible crop.
`ImageFilter::Nearest` always samples the base level for pixel art.

## Caveats / Unsupported

- Changed lists with backdrop blur, blurred or filtered layers, or non-normal layer blending receive a full redraw. Clipping, transforms, shadows and ordinary opacity groups support partial updates.
- The painter also falls back to a full redraw on ambiguous scope changes, a target change, more than eight separate rectangles, coverage of at least 75% or a recording above the 32 MiB comparison budget. Immutable images and text are shared with the list. Reuse those objects across frames to avoid conservative invalidation.
- Imported surfaces, HDR and custom shaders are unsupported. Shadows and blur use a three-pass box approximation.
- SVG support parses path data, including curves and elliptical arcs. It does not load complete SVG documents.
- Frames are limited to 32,768 pixels per side and 16,777,216 total pixels. Nesting, layer storage, path complexity and blur radius are bounded. PNG I/O uses the [shared codec](../../media/png).

Run `bazelisk test //lib/rune/paint:all` for placement, clipping, filters, text, damage and readback tests.
