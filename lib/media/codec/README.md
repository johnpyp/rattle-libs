# Shared image frames

```rattle
#![dialect(Rust)]

use rattle_media_codec::{Limits, Pixels, Result};

fn swatch() -> Result<Pixels> {
    let limits = Limits { max_pixels: 8, ..Limits::default() };
    let mut frame = Pixels::new(4, 2, &limits)?;
    let blue = [32, 96, 224, 255];
    frame.row_mut(1).unwrap().copy_from_slice(&blue.repeat(4));
    assert_eq!(frame.stride(), 16);
    assert_eq!(frame.rgba().len(), 32);
    Ok(frame)
}

fn main() -> Result<()> {
    let frame = swatch()?;
    assert_eq!(frame.row(0).unwrap(), &[0; 16]);
    assert_eq!(&frame.row(1).unwrap()[..4], &[32, 96, 224, 255]);
    Ok(())
}
```

The top row stays transparent black. The second row holds four opaque blue
pixels. Run `bazelisk run //lib/media/examples:frames` to see the [example](../examples/frames.rt)
pass this frame through six independent codecs.

Depend on `//lib/media/codec:rattle_media_codec` for the frame and limits
alone. [PNG](../png/README.md), [JPEG](../jpeg/README.md), [WebP](../webp/README.md),
[BMP](../bmp/README.md), [GIF](../gif/README.md), [TIFF](../tiff/README.md),
[resize](../resize/README.md), [palette](../palette/README.md) and the
[image pipeline](../README.md) all re-export the same `Pixels` and `Limits`.

## Own or borrow pixel data

- `Pixels::new(w, h, &limits)?` allocates a zeroed, straight-alpha RGBA8 frame.
- `Pixels::from_rgba(w, h, bytes, &limits)?` takes a `Vec<u8>` without copying.
  Its length must be exactly `limits.rgba_len(w, h)?`.
- `row(y)` and `row_mut(y)` borrow an entire scanline. Row zero is the top.
  An index outside the frame returns `None`.
- `rgba()` and `rgba_mut()` borrow the whole buffer. `into_rgba()` returns
  ownership. Cloning a frame copies its pixels.

## Orient and crop without a file codec

```rattle
#![dialect(Rust)]

use rattle_media_codec::{Limits, Orientation, Pixels, Rect, Result, crop};

fn main() -> Result<()> {
    let limits = Limits::default();
    let strip = Pixels::from_rgba(2, 1, vec![9, 8, 7, 255, 6, 5, 4, 128], &limits)?;
    let turn = Orientation::from_exif(6).unwrap();
    let upright = turn.apply(strip, &limits)?;
    let bottom = crop(&upright, Rect::new(0, 1, 1, 1), &limits)?;
    assert_eq!(bottom.rgba(), &[6, 5, 4, 128]);
    Ok(())
}
```

Compose transformations with `first.then(second)` before touching the pixels.
`Orientation::clockwise` accepts positive and negative multiples of 90 degrees.
The crop coordinates refer to the frame passed to `crop`.

## Implement a codec

`binary::Reader` advances through a borrowed slice and returns `Error::Truncated`
on a short read. `word` and `dword` use little-endian byte order. The
[GIF](../gif/src/lzw.rt) and [TIFF](../tiff/src/strips.rt) readers unpack
codes in opposite bit orders but share the same LZW dictionary. Supply
`Lzw::Gif(min_bits)` or `Lzw::Tiff`, the expected output length, limits and
a callback reading the next code at the requested width. The caller retains
responsibility for stream framing and checking the terminator.

## Set a budget

| Limit | Default | Applies to |
| --- | ---: | --- |
| `max_pixels` | 67,108,864 | Each canvas |
| `max_frames` | 65,536 | Frames per animation |
| `max_animation_pixels` | 1,073,741,824 | Sum of frame rectangle areas per pass |
| `max_input_bytes` | 256 MiB | Compressed input |
| `max_output_bytes` | 256 MiB | Encoded output |
| `max_metadata_bytes` | 8 MiB | Metadata handled by a codec or transform |
| `max_scratch_bytes` | 256 MiB | Codec and transform workspace |

`Info::new(format, width, height, &limits)?` checks that a canvas of the
given dimensions can be represented. Empty dimensions produce `Error::Invalid`.
Excessive dimensions or a budget overrun produce `Error::Limit`. The
[pixel bounds](../pixels/README.md) establish a positive signed 32-bit
row pitch and a total size representable by `isize`.

For GIF, APNG and animated WebP, sequence readers and writers check
the frame count and total work before processing the first raster.
Repeated plays consume another pass of work. One composited canvas uses
the pixel budget. Temporary rasters and any saved restore-previous
rectangles count against scratch space.

## Caveats / Unsupported

Use a format-specific codec to validate and decode a file. This package
provides no row padding, borrowed backing storage,
premultiplied channels, floating-point samples or color conversion. Limits
apply independently. Input bytes, source and destination frames, temporary
buffers and encoded output may all be live together.

Run `bazelisk test //lib/media/codec:all //lib/media/examples:frames_test`.
