# WebP

Encode and decode straight-alpha RGBA8 with `//lib/media/webp:rattle_webp`.
The default lossless encoder preserves every channel, even the RGB bytes of
the second, fully transparent pixel.

```rattle
#![dialect(Rust)]

use rattle_webp::{Limits, Options, Pixels, Result, decode, encode, probe};

fn main() -> Result<()> {
    let limits = Limits::default();
    let pixels = Pixels::from_rgba(2, 1, vec![23, 45, 91, 255, 11, 22, 33, 0], &limits)?;
    let bytes = encode(&pixels, &Options::default(), &limits)?;
    let info = probe(&bytes, &limits)?;
    assert_eq!((info.width, info.height), (2, 1));
    assert_eq!(decode(&bytes, &limits)?, pixels);
    println!("Encoded {} bytes", bytes.len());
    Ok(())
}
```

Run [the example](examples/roundtrip.rt) with
`bazelisk run //lib/media/webp:roundtrip`. Test both examples and the codec
with `bazelisk test //lib/media/webp:all`.

## Choosing compression

`Options::default()` selects `lossless: true` and `quality: 80`.
For photos, `Options { lossless: false, quality: 85 }` selects VP8 with
4:2:0 chroma. The alpha channel stays lossless. Quality ranges from 0 to
100. A value outside that range returns `Error::BadOptions`.

For VP8L, quality controls search effort, following the [WebP encoder convention](https://developers.google.com/speed/webp/docs/cwebp).
All three settings preserve exact pixels.

| Quality | Strategy |
| --- | --- |
| 0–29 | Fast preview with a fixed predictor or palette, a bounded copy dictionary and one entropy group |
| 30–89 | Adaptive transforms, color cache selection and tiled entropy codes |
| 90–100 | Wider copy search and an additional nearby-copy candidate |

## Animations

`decode` returns the first composited canvas. To process a full pass, borrow
each canvas until the next `next_frame` call. Clone only frames you need
to keep. This [tested function](examples/roundtrip.rt) sums frame delays
without retaining earlier pixels. `frame_index()` identifies the next frame
and `reset()` starts a new pass without reparsing the container. To share a
viewer with GIF and APNG, use the [common decoder](../README.md#play-an-animation).

```rattle
use rattle_webp::{AnimationDecoder, Limits, Result};

fn duration(bytes: &[u8], limits: &Limits) -> Result<u64> {
    let mut decoder = AnimationDecoder::new(bytes, limits)?;
    let mut total = 0;
    while let Some(frame) = decoder.next_frame()? {
        total += u64::from(frame.duration_ms);
    }
    Ok(total)
}
```

Use `encode_animation` with an `Animation` canvas and borrowed `FrameInput`
rectangles. Coordinates are even pixel offsets. Durations are 24-bit
milliseconds. A loop count of zero requests indefinite playback. The
[animation tests](src/tests/animation.rt) exercise partial frames, blending
and disposal against independently encoded samples.

## Resource limits

`probe` checks the complete RIFF envelope, frame headers and canvas
dimensions without allocating pixels. It leaves entropy decoding to
`decode`. The same `Limits` value bounds compressed input, canvas pixels,
encoded output, cumulative metadata and live heap scratch buffers.
`max_frames` and `max_animation_pixels` bound frame count and the sum of
the frame rectangle areas in one pass.
An oversized input returns `Error::Limit("input bytes")`. An exhausted
transform budget returns `Error::Limit("scratch bytes")`. Lower lossless
effort can reduce temporary storage.

See [source and license notices](NOTICE.md), [RFC 9649](https://www.rfc-editor.org/rfc/rfc9649.html)
and [RFC 6386](https://www.rfc-editor.org/rfc/rfc6386.html).

## Caveats / Unsupported

- Supply complete RIFF WebP files. Raw VP8 packets and incremental network
  input are outside this API. Frames are limited to 16,383 pixels per axis
  for VP8 and 16,384 for VP8L.
- Use the [media pipeline](../README.md) for metadata handling. This codec skips ICC,
  EXIF and XMP payloads and emits no metadata or color-profile transformations.
- Animation compositing follows libwebp's integer RGBA behavior. Cleared
  areas become transparent black. The suggested background is available
  through `animation()`. Playback scheduling and loop repetition belong to
  the caller.
- Lossy quality 100 still uses chroma subsampling. There is no near-lossless
  preprocessing or target-file-size search.
