# rattle_palette

Use `//lib/media/palette:rattle_palette` and `@rattle//library/std` to turn
a straight-alpha RGBA8 frame into a color table and one byte per pixel.
The same quantizer serves indexed PNGs and GIFs. Choose how to handle
partial transparency before building the palette.

```rattle
#![dialect(Rust)]

use rattle_palette::{Alpha, Limits, Pixels, Quantize, Result};

fn main() -> Result<()> {
    let limits = Limits::default();
    let pixels = Pixels::from_rgba(2, 1, vec![90, 30, 0, 100, 20, 50, 90, 200], &limits)?;
    let colors = Quantize { colors: 16, dither: false };

    let rgba = colors.apply(&pixels, &limits)?;
    let first = rgba.palette[rgba.indices[0] as usize];
    assert_eq!(first, [90, 30, 0, 100]);

    let masked = colors.apply_with(&pixels, Alpha::Binary, &limits)?;
    assert_eq!(masked.indices, vec![0, 1]);
    assert_eq!(masked.palette, vec![[0; 4], [20, 50, 90, 255]]);
    Ok(())
}
```

## Choose alpha and dithering

- `apply` uses `Alpha::Full`. Red, green, blue and alpha all participate in
  color selection. The resulting `Indexed` has `width`, `height`, `palette`
  and row-major `indices`. Pass those fields directly to
  [`rattle_png::encode_indexed`](../png/README.md).
- `Alpha::Binary` maps every alpha below 128 to transparent black at index
  zero. Remaining colors become opaque. A fully opaque input can use the
  entire palette.
- `Alpha::ReserveTransparent` always sets aside index zero. The
  [GIF writer](../gif/README.md) uses it for patches that must clear their
  region after display.

Choose 2 through 256 colors. The bound includes any transparent slot.
A frame with fewer distinct colors may have fewer entries. Enable `dither`
for gradients when the palette is small. Floyd–Steinberg diffusion trades
a little local noise and two rows of scratch space for smoother transitions.

## Caveats / Unsupported

Training uses deterministic, population-weighted median cut on at most
262,144 samples. A rare color in a large image may be approximated even when
the total number of source colors fits the palette. There is no shared
multi-frame training, caller-supplied palette or color-space conversion.
The index buffer uses one byte per sample regardless of palette size.

See [source notices](../NOTICE.md) and [Bun's MIT license](../LICENSE.bun).
