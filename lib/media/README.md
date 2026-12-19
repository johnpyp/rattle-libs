# rattle_media

```rattle
#![dialect(Rust)]

use rattle_media::{Format, Image, Limits, Pipeline, Result};

fn thumbnail(source: &[u8]) -> Result<Vec<u8>> {
    let limits = Limits { max_pixels: 12_000_000, ..Limits::default() };
    Pipeline::new(source)
        .limits(limits)
        .thumbnail(128, 128)
        .flatten([255, 255, 255])
        .encode(Format::Png)
}

fn main() -> Result<()> {
    let banner = Image::from_rgba(320, 200, [255, 128, 0, 128].repeat(320 * 200))?;
    let source = banner.encode(Format::Png)?;
    let preview = Image::decode(&thumbnail(&source)?)?;
    assert_eq!((preview.width(), preview.height()), (128, 80));
    assert_eq!(&preview.pixels.rgba()[..4], &[255, 191, 127, 255]);
    Ok(())
}
```

Add `//lib/media:rattle_media` and `@rattle//library/std` to your dependencies.
Run the [standalone example](examples/thumbnail.rt) with
`bazelisk run //lib/media/examples:thumbnail`. It makes a 128 × 80 PNG from
a 320 × 200 translucent source. For an application that only needs raw
[RGBA frames](codec/README.md) and selected codecs, see the
[standalone example](examples/frames.rt).

## Choose a starting point

- `probe(bytes, &limits)?` reads the stored dimensions and format before orientation. A header probe cannot guarantee a complete image.
- `Image::decode_with(bytes, &limits)?` gives upright pixels and metadata. For files and streams, `Image::read(reader, &limits)?` reads at most one byte beyond the input limit. The caller opens the source.
- `Pixels::from_rgba(w, h, bytes, &limits)?` takes ownership of a tightly packed RGBA8 buffer with straight alpha. `Image::new(pixels)` wraps that buffer without copying it. Use `row_mut(y)` to edit a scanline or `into_rgba()` to reclaim it.
- `image.pipeline()` consumes an existing image. `Pipeline::new(bytes)` borrows encoded input. Transform setters are lazy. Call `render()?` to get an image or `encode(format)?` to get bytes. `image.write(writer, &output, keep, &limits)?` finishes encoding before writing.

## Use just one codec

For a tray icon, depend on `//lib/media/png:rattle_png`,
`//lib/media/resize:rattle_resize` and `@rattle//library/std`. PNG decoding
and resizing share one frame type and the same allocation limits.

```rattle
#![dialect(Rust)]

use rattle_png::{Limits, Pixels, Result, decode, encode, Options};
use rattle_resize::Resize;

fn tray_icon(file: &[u8], limits: &Limits) -> Result<Pixels> {
    let frame = decode(file, limits)?;
    Resize::thumbnail(32, 32).apply_owned(frame, limits)
}

fn main() -> Result<()> {
    let limits = Limits { max_pixels: 262_144, ..Limits::default() };
    let frame = Pixels::new(96, 48, &limits)?;
    let file = encode(&frame, &Options::default(), &limits)?;
    let icon = tray_icon(&file, &limits)?;
    assert_eq!((icon.width(), icon.height()), (32, 16));
    Ok(())
}
```

All six [codecs](#codec-support) expose `probe`, `decode` and `encode`.
Standalone decoding returns the stored raster. Choose the full pipeline
when you want orientation or color conversion. The [resize guide](resize/README.md)
covers planning a crop and reusing a frame when its size already fits.

## Build a transform

```rattle
use rattle_media::{Blend, Filter, Fit, Output, Pipeline, Pixels, Resize, Result, jpeg};

fn cover(source: &[u8], badge: &Pixels) -> Result<Vec<u8>> {
    let size = Resize {
        fit: Fit::Cover,
        filter: Filter::Lanczos3,
        linear: true,
        ..Resize::new(640, 360)
    };
    let options = jpeg::Options { progressive: true, quality: 86, ..jpeg::Options::default() };
    Pipeline::new(source)
        .resize_with(size)
        .composite(badge, 12, 12, Blend::Over)
        .flatten([255, 255, 255])
        .encode_with(&Output::Jpeg(options))
}
```

The pipeline applies EXIF orientation, clockwise quarter turns, vertical
`flip`, horizontal `flop`, crop, resize, color adjustments, layers, then
background flattening. Each setter replaces its stage. Layers accumulate in
insertion order. To apply a second operation of the same kind, finish the
first pipeline with `render()?` and call `pipeline()` on its result.

`resize(w, h)` stretches to an exact size. Pass zero for one dimension to
derive it from the other. `Fit::Inside` preserves aspect ratio inside a box,
`Fit::Cover` crops centrally to fill it, and `thumbnail` fits without enlargement.
The default is Lanczos3. Other choices are nearest, box, bilinear, Mitchell,
Catmull–Rom cubic, Lanczos2, MKS2013 and MKS2021. Filtered resizes use
premultiplied color internally. Set `linear` only for sRGB input when
linear-light interpolation is desired. JPEG thumbnails can decode fewer
samples per DCT block to save time and memory. This reduction averages
gamma-encoded samples and may darken fine high-contrast detail. Set
`Resize.linear = true` for a full-resolution decode before filtering.
Nearest-neighbor selection also keeps the original samples.

For a small preview, `image.placeholder(&limits)?` returns a new image up to
32 pixels per side. `thumbhash::encode` and `thumbhash::decode` expose the
portable hash itself. A blurred preview still reveals visual information.

## Make an indexed icon

```rattle
use rattle_media::{Output, Pipeline, Quantize, Result, Retain, png};

fn icon(source: &[u8]) -> Result<Vec<u8>> {
    let colors = Quantize { colors: 64, dither: true };
    Pipeline::new(source)
        .thumbnail(48, 48)
        .retain(Retain::None)
        .encode_with(&Output::IndexedPng(png::Options::default(), colors))
}
```

Choose 2 to 256 colors. Dithering spreads quantization error across
neighboring pixels. `colors.apply(&pixels, &limits)?` gives the palette
and index plane directly. The [palette library](palette/README.md) also exposes
binary transparency for GIF. This icon omits the source ICC and EXIF blocks.

## Play an animation

```rattle
use rattle_media::{AnimationDecoder, Limits, Result};

fn one_pass(bytes: &[u8]) -> Result<u64> {
    let limits = Limits { max_frames: 1_000, ..Limits::default() };
    let mut decoder = AnimationDecoder::new(bytes, &limits)?;
    let mut total = 0;
    while let Some(frame) = decoder.next_frame()? {
        total += u64::from(frame.duration_ms);
    }
    Ok(total)
}
```

`AnimationDecoder::new` accepts GIF, APNG and animated WebP. For a viewer
that also handles stills, use `AnimationDecoder::detect(bytes, &limits)?`.
It returns `None` for an ordinary still format. A one-image GIF is a valid
sequence. Use `Image::decode_with` for still pixels.

Each `frame.pixels` borrows the composited RGBA8 canvas until the next
decoder operation. `frame_index()` identifies the next frame, starting at
zero. `frame_count()` excludes a separate APNG poster. `next_frame()` ends
after one pass. `reset()` rewinds the validated stream. The caller decides
when to repeat, using `animation().loop_count` for total plays, zero for
infinite. For precise scheduling use `frame.delay`. Summing rounded
milliseconds can drift with fractional APNG delays.

Run `bazelisk run //lib/media/examples:animation` to try the
[three-format example](examples/animation.rt). See the [APNG](png/README.md#animated-png)
and [WebP](webp/README.md#animations) guides for their format-specific controls.

### Write an animated GIF

```rattle
use rattle_media::{Animation, Disposal, Limits, Pixels, Result, gif};

fn blink(base: &Pixels, badge: &Pixels) -> Result<Vec<u8>> {
    let mut canvas = Animation::new(base.width(), base.height());
    canvas.loop_count = 2;
    let mut patch = gif::FrameInput::new(badge, 40);
    patch.x = 1;
    patch.disposal = Disposal::Previous;
    let frames = [gif::FrameInput::new(base, 120), patch];
    gif::encode_animation(&canvas, &frames, &gif::Options::default(), &Limits::default())
}
```

The second frame draws a badge one pixel from the left. Its rectangle
must fit the canvas. GIF uses local palettes and transparent pixels skip
the destination. Durations must be multiples of 10 ms from 0 to 655,350 ms.
`Disposal::Keep` leaves the rectangle unchanged. `Background` clears it
before the next frame and `Previous` restores the covered pixels.

The [GIF89a controls](https://www.w3.org/Graphics/GIF/spec-gif89a.txt)
include a user-input flag. Playback policy belongs to the caller. The
[Netscape loop extension](https://github.com/google/wuffs/blob/main/std/gif/decode_gif.wuffs)
stores repeats after the first play, so `loop_count` supports 1 to 65,536
total plays or zero for infinite playback. The reader also accepts ANIMEXTS.

## Codec support

| Format | Read | Write |
| --- | --- | --- |
| [PNG](png/README.md) | Standard depths, Adam7, palettes, color keys and APNG | RGBA8, indexed palettes and RGBA8 animation |
| [JPEG](jpeg/README.md) | Sequential, progressive, arithmetic, lossless and scaled decode | Sequential or progressive, quality and subsampling |
| [WebP](webp/README.md) | VP8, VP8L, alpha and animation | Lossy or lossless stills and animation |
| [BMP](bmp/README.md) | 1/4/8-bit palettes, 16/24/32-bit rows and bitfields | BGRA with explicit alpha or padded BGR24 |
| [GIF](gif/README.md) | GIF87a and GIF89a, interlace, palettes and disposal | Indexed stills and animation, binary transparency |
| [TIFF](tiff/README.md) | First classic TIFF page, both byte orders, strips, grayscale, palette, RGB and RGBA | Straight-alpha RGBA8, raw or Deflate |

`Output::new(format)?` selects defaults. `Output::encode(&pixels, &limits)?`
borrows a frame. The default WebP encoder is lossless. Its quality controls
search effort, from fast (0–29) through balanced (30–89) to thorough
(90–100). All three preserve exact pixels. Set `lossless: false` to trade
quality for file size instead.

For JPEG set `limits.max_output_bytes` and use
`image.fit_jpeg(&options, Retain::Color, &limits)?` to search for a quality
that fits. It returns the bytes and chosen quality. JPEG drops alpha.
Use `flatten` to choose a background.

## Convert an image for an sRGB display

By default, color samples keep their original encoding. Use `to_srgb()`
when combining images from different sources or exporting to a format
that cannot carry the source color profile. It converts the upright,
cropped pixels before resizing or adding layers. It also removes the old
color tags so another reader will not convert the result twice.

```rattle
#![dialect(Rust)]

use rattle_media::{Format, Image, Pipeline, Result};

fn main() -> Result<()> {
    // A linear RGB source. This tag is also read from real PNG cICP chunks.
    let mut photo = Image::from_rgba(1, 1, vec![128, 0, 255, 43])?;
    photo.metadata.cicp = Some([1, 8, 0, 1]);
    let png = photo.encode(Format::Png)?;
    let display = Pipeline::new(&png).to_srgb().render()?;
    assert_eq!(display.pixels.rgba(), &[188, 0, 255, 43]);
    assert!(display.metadata.cicp.is_none());
    Ok(())
}
```

`to_srgb()` assumes sRGB for untagged input. A supported full-range RGB
CICP description takes precedence over ICC. An unsupported CICP description
can fall back to a companion [ICC profile](icc/README.md). If neither
description can be used, explicit conversion returns an error. The conversion
preserves straight alpha and uses the full JPEG samples. Enable
`Resize.linear` separately for linear-light resampling. Supply layer pixels
and background colors in the destination space.

For animations, compile `let convert = metadata.srgb_transform()?;` once
after reading the metadata. Apply `convert.apply(&mut canvas)?;` to a copy
of each frame’s composited pixels. Future frames still need the previous
canvas in its source space.

## Metadata and limits

`Metadata::read(bytes, &limits)?` extracts the available labels without
decoding pixels. Orientation is applied once by default. Use
`auto_orient(false)` to keep the stored axes. The default `Retain::Color`
writes compatible RGB profiles and omits camera metadata. `Retain::All`
opts into EXIF, which can include location data. `Retain::None` strips
source metadata when encoding. `render()` keeps the metadata for inspection.

| Format | Retained metadata |
| --- | --- |
| PNG | ICC, cICP and optional EXIF |
| JPEG, WebP | ICC and optional EXIF |
| TIFF | ICC and optional orientation |
| GIF | ICC application extension before the first image |
| BMP | None |

Color-convert a PNG with only a cICP tag before writing to another format
if its colors are outside sRGB. Camera thumbnails are never regenerated.

The defaults allow 67,108,864 pixels per canvas, 256 MiB each for input,
output and scratch space, and 8 MiB of metadata. A sequence may contain up to 65,536 frames and
1,073,741,824 pixels across all frame rectangles in one pass.
[Limits](codec/README.md#set-a-budget) apply separately.
Plan for source and destination buffers, compressed bytes, codec workspace,
and scratch buffers to coexist. Select smaller limits for untrusted uploads.
The [pixel helpers](pixels/README.md) have machine-checked size and bounds
contracts. Codec and transform correctness is covered by tests.

## Caveats / Unsupported

- The still pipeline returns the first GIF or WebP canvas, the default PNG
  image or the first TIFF page. It does not transcode whole animations.
  Sequence decoding uses stored coordinates without EXIF orientation.
- GIF output reduces alpha below 128 to transparent and all other pixels
  to opaque. The decoder clears to transparent black for a frame with
  transparency or without a global table. Otherwise it uses the global
  background color. Plain-text extensions are skipped.
- BMP accepts Windows DIB headers from 40 bytes and contiguous channel
  masks of up to eight bits. BI_RGB's high byte is reserved. Use bitfields
  for alpha. RLE and OS/2 core headers are unsupported.
- Classic TIFF reads contiguous unsigned grayscale and palette strips
  at 1, 2, 4, 8 or 16 bits per sample. Multiple channels require 8 or 16
  bits each. Compression may be absent, PackBits, LZW or Deflate. Output
  uses one little-endian RGBA8 strip. BigTIFF, tiles, planar channels,
  signed or floating-point samples and JPEG strips are unsupported.
- `rotate` accepts multiples of 90 degrees. The pipeline works in RGBA8,
  including when the source has 16-bit samples.
- The [signature reader](types/README.md) recognizes HEIC, HEIF and AVIF.
  Those formats have no decoder here. The library identifies some audio,
  video and document formats without processing their contents.

Run `bazelisk test //lib/media/...` for the library, codec, example and
interoperability tests. See [measurements](PERFORMANCE.md) for reproducible
timings and optional comparisons with Bun and ImageMagick, and [notices](NOTICE.md)
for source provenance.
