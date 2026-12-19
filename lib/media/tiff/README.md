# rattle_tiff

Use `//lib/media/tiff:rattle_tiff` and `@rattle//library/std` for classic
TIFF. A scanner may record rotation in a tag while leaving the stored
rows unchanged. Read that tag separately and rotate only for display.

```rattle
#![dialect(Rust)]

use rattle_tiff::{
    Level, Limits, Options, Orientation, Pixels, Result, Tags, decode, encode_with_tags, tags,
};

fn main() -> Result<()> {
    let limits = Limits::default();
    let scan = Pixels::from_rgba(2, 1, vec![9, 18, 27, 255, 40, 50, 60, 128], &limits)?;
    let options = Options { deflate: Some(Level::Fast) };
    let labels = Tags { orientation: Orientation::Rotate90, icc: None };
    let file = encode_with_tags(&scan, &options, labels, &limits)?;

    let stored = decode(&file, &limits)?;
    assert_eq!(stored, scan);
    let display = tags(&file, &limits)?.orientation.apply(stored, &limits)?;
    assert_eq!((display.width(), display.height()), (1, 2));
    assert_eq!(display.row(1).unwrap(), &[40, 50, 60, 128]);
    Ok(())
}
```

## Read only what you need

- `probe(bytes, &limits)?` returns the stored dimensions. `tags` visits
  the first directory and borrows any ICC profile from the input. Neither
  operation needs to decompress strips.
- `decode` expands the first page to [straight-alpha RGBA8](../codec/README.md).
  It handles horizontal prediction and unassociates associated alpha before
  rounding higher-precision samples to bytes.
- `encode(&pixels, &Options::default(), &limits)?` writes one raw strip.
  `deflate: Some(Level::Fast)` compresses it. To keep a profile on an
  unchanged raster, pass the borrowed `Tags` directly to `encode_with_tags`.
  After rotating the pixels, reset the orientation to `Orientation::Normal`.

For automatic orientation and optional conversion to sRGB, use the
[image pipeline](../README.md#convert-an-image-for-an-srgb-display).

## Caveats / Unsupported

The reader accepts either byte order, contiguous unsigned grayscale and
palette samples at 1, 2, 4, 8 or 16 bits, and RGB or alpha channels at 8
or 16 bits. Strips can be raw, PackBits, LZW or Deflate. The writer emits
little-endian RGBA8. No BigTIFF, additional pages, tiles, planar channels,
signed or floating-point samples, JPEG strips, arbitrary tag preservation
or ICC conversion.

See [format and source notices](../NOTICE.md).
