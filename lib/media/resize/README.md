# rattle_resize

Use `//lib/media/resize:rattle_resize` and `@rattle//library/std` to resize
an RGBA8 frame without depending on any file codec. A tray icon usually
needs to retain its proportions. A cover image needs to fill its slot.
Plan either operation before allocating a destination.

```rattle
#![dialect(Rust)]

use rattle_resize::{Filter, Fit, Limits, Pixels, Resize, Result};

fn main() -> Result<()> {
    let limits = Limits { max_pixels: 4096, ..Limits::default() };
    let icon = Pixels::from_rgba(64, 32, [64, 128, 192, 160].repeat(64 * 32), &limits)?;
    let small = Resize::thumbnail(16, 16);
    assert_eq!(small.plan(64, 32, &limits)?.dimensions(), (16, 8));
    let preview = small.apply(&icon, &limits)?;
    assert_eq!(&preview.rgba()[..4], &[64, 128, 192, 160]);

    let square = Resize {
        fit: Fit::Cover,
        filter: Filter::Box,
        linear: true,
        ..Resize::new(16, 16)
    };
    let plan = square.plan(icon.width(), icon.height(), &limits)?;
    assert_eq!(plan.source_extent(), (32.0, 32.0));
    let tile = square.apply_owned(icon, &limits)?;
    assert_eq!((tile.width(), tile.height()), (16, 16));
    Ok(())
}
```

## Size the destination

| Request | Effect |
| --- | --- |
| `Resize::new(w, h)` | Stretch to the exact dimensions with `Fit::Fill`. |
| `Resize::new(w, 0)` | Derive height from width. One dimension may be zero. |
| `Fit::Inside` | Preserve aspect ratio within the box. |
| `Fit::Cover` | Center a crop in source space and fill the box. |
| `Resize::thumbnail(w, h)` | Fit inside the box and avoid enlargement. |

`plan` checks the input and output pixel budgets. `dimensions()` returns the
exact destination. `source_extent()` reports the sampled width and height,
including fractional edges. `apply` borrows the source. `apply_owned` consumes
it and returns the original allocation when `plan.unchanged()` is true.

## Choose a filter

The default is Lanczos3. Try nearest for pixel art, box for small previews
or bilinear for inexpensive enlargement. Other choices are Mitchell,
Catmull–Rom, Lanczos2, MKS2013 and MKS2021. Filtered paths use premultiplied
color internally to avoid halos along translucent edges. For sRGB data,
set `linear: true` to interpolate in linear light. A black and white pair
then averages to about 188 instead of 128.

## Caveats / Unsupported

Input and output are tightly packed, straight-alpha RGBA8. No ICC handling,
arbitrary crop offsets, rotations or file I/O. Use the
[image pipeline](../README.md) for combined transforms. Nearest copies the
selected pixel regardless of `linear`. Resampling can still exceed the
[scratch budget](../codec/README.md#set-a-budget) after planning succeeds.

See [source notices](../NOTICE.md) and [Bun's MIT license](../LICENSE.bun).
