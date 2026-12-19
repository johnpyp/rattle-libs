# rattle_bmp

Use `//lib/media/bmp:rattle_bmp` with `@rattle//library/std` to exchange
Windows bitmaps. Rows in memory run top to bottom in RGBA8
with straight alpha. Storage direction and row padding stay in the codec.

```rattle
#![dialect(Rust)]

use rattle_bmp::{Limits, Options, Pixels, Result, decode, encode, probe};

fn main() -> Result<()> {
    let limits = Limits { max_pixels: 1_000_000, ..Limits::default() };
    let badge = Pixels::from_rgba(1, 2, vec![255, 64, 0, 80, 0, 24, 96, 255], &limits)?;
    let bytes = encode(&badge, &Options::default(), &limits)?;
    let header = probe(&bytes, &limits)?;
    assert_eq!((header.width, header.height), (1, 2));
    assert_eq!(decode(&bytes, &limits)?, badge);

    // A reader that only accepts BGR24 needs an opaque image.
    let rgb = Options { top_down: true, rgb: true };
    let file = encode(&badge, &rgb, &limits)?;
    let opaque = decode(&file, &limits)?;
    assert_eq!(opaque.row(0).unwrap(), &[255, 64, 0, 255]);
    assert_eq!(opaque.row(1).unwrap(), &[0, 24, 96, 255]);
    Ok(())
}
```

## Choose a layout

- The default writes bottom-up BGRA with explicit channel masks. Use this
  for an exact alpha round trip, including the RGB of transparent pixels.
- `top_down: true` writes the first visible row first. Decoding normalizes
  either direction.
- `rgb: true` emits BGR24 with four-byte row alignment and discards alpha.
  For soft edges, [flatten against a background](../README.md#build-a-transform)
  before encoding.

`probe` checks the header and budget without unpacking samples. Pass the
same [limits](../codec/README.md#set-a-budget) to `decode` and `encode`.
A small input can still describe a large canvas.

## Caveats / Unsupported

Supports Windows DIB headers starting at 40 bytes, 1/4/8-bit palettes,
16/24/32-bit rows and contiguous bitfields up to eight bits per channel.
The reserved high byte of a 32-bit BI_RGB pixel is ignored. No OS/2 core
headers, RLE, embedded JPEG/PNG, indexed encoding or color conversion.

See [source notices](../NOTICE.md) and [Bun's MIT license](../LICENSE.bun).
