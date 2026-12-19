# JPEG

```rattle
#![dialect(Rust)]

use rattle_jpeg::{Limits, Options, Pixels, Result, Subsampling, decode_scaled, encode};

fn preview(pixels: &Pixels) -> Result<Pixels> {
    let limits = Limits::default();
    let settings = Options {
        quality: 88,
        progressive: true,
        subsampling: Subsampling::S444,
    };
    let compressed = encode(pixels, &settings, &limits)?;
    decode_scaled(&compressed, &limits, 2)
}

fn main() -> Result<()> {
    let swatch = [32, 96, 224, 255].repeat(31 * 15);
    let source = Pixels::from_rgba(31, 15, swatch, &Limits::default())?;
    let small = preview(&source)?;
    assert_eq!((small.width(), small.height()), (16, 8));
    Ok(())
}
```

Use `//lib/media/jpeg:rattle_jpeg` for a native Rattle codec. Run the
[standalone example](../examples/frames.rt) with
`bazelisk run //lib/media/examples:frames`. It creates a progressive JPEG
from the same [RGBA frame](../codec/README.md) used for PNG, then decodes
a half-size preview.

- `probe` checks dimensions and headers through the first scan. A
  recognizable header can belong to a coding mode the decoder cannot read.
- `decode` returns opaque RGBA8. DCT input may be grayscale, RGB, YCbCr,
  inverted CMYK or YCCK.
- `decode_scaled` accepts denominators 1, 2, 4 and 8. `decode_eighths`
  accepts numerators 1 through 8. The reduced DCT rounds dimensions up.
  Lossless scans retain full dimensions. The original canvas must always
  fit the pixel budget.
- `encode` writes YCbCr and discards alpha. Composite transparent pixels
  first if the background matters. Quality ranges from 1 to 100 and defaults
  to 90 with sequential coding and 4:2:0 sampling. Use `S422` for less
  chroma reduction or `S444` for sharp colored edges. Progressive encoding
  uses four scans and optimized Huffman tables.

## Caveats / Unsupported

The decoder handles 8-bit sequential and progressive DCT with Huffman or
arithmetic coding. Lossless Huffman decoding accepts grayscale, RGB or
CMYK at 2 through 8 bits. Dimensions are limited to 65,500 per axis.
Higher precision, hierarchical images, arithmetic lossless coding and
sampling factors that require fractional upsampling are unsupported.
Decoding tolerates some entropy errors and requires a real end marker.

The encoder writes baseline-compatible sequential or progressive JPEG.
Lossless and arithmetic encoding are unsupported. Use the [image pipeline](../README.md)
for ICC profiles and EXIF orientation.

## Verification and attribution

Run `bazelisk test //lib/media/jpeg/... //lib/media/examples:frames_test`.
The [interoperability test](tests/interop.py) compares decoded pixels to
independent libjpeg-turbo 3.2.1 fixtures and sequential output to cjpeg
bytes. To regenerate synthetic fixtures with cjpeg and djpeg installed,
run `python3 lib/media/jpeg/tests/interop.py --generate`. The library and
its Bazel tests run without those executables.

This software is based in part on the work of the Independent JPEG Group. See [provenance](NOTICE.md), [licensing](LICENSE.md) and [the IJG notice](README.ijg).
