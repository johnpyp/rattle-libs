# PNG

```rattle
#![dialect(Rust)]

use rattle_png::{Limits, Options, Result, decode, encode, encode_indexed};

fn rewrite(bytes: &[u8]) -> Result<Vec<u8>> {
    let limits = Limits { max_pixels: 16_000_000, ..Limits::default() };
    let frame = decode(bytes, &limits)?;
    encode(&frame, &Options::default(), &limits)
}

fn main() -> Result<()> {
    let limits = Limits::default();
    let colors = [[0, 0, 0, 0], [32, 96, 224, 255]];
    let icon = encode_indexed(2, 2, &[0, 1, 1, 0], &colors, &Options::default(), &limits)?;
    let rgba = rewrite(&icon)?;
    assert_eq!(decode(&icon, &limits)?, decode(&rgba, &limits)?);
    Ok(())
}
```

Use `//lib/media/png:rattle_png` for bounded still images and APNG sequences.
Run the [standalone example](../examples/frames.rt) with
`bazelisk run //lib/media/examples:frames`. It verifies that rewriting
an indexed PNG preserves its RGBA samples.

`probe` checks the signature, header, dimensions and header checksum.
`decode` additionally checks chunk order, CRCs, the zlib stream and
scanlines. Consecutive IDAT chunks and Adam7 passes feed a straight-alpha
[RGBA8 frame](../codec/README.md). Color-key comparisons use the original
sample precision.

## Encode a palette

Supply one index byte per pixel and 1 to 256 RGBA entries. In the example
above, the two blue pixels run from top right to bottom left. The encoder
packs indices into the smallest legal sample width and preserves palette
order. Use `encode_rgba` to borrow a tightly packed frame. The default
encoder uses adaptive row filtering and fast DEFLATE.

## Animated PNG

```rattle
use rattle_png::{
    Animation, Delay, Disposal, FrameInput, Limits, Options, Pixels, Result, encode_animation,
};

fn overlay(base: &Pixels, badge: &Pixels) -> Result<Vec<u8>> {
    let mut canvas = Animation::new(base.width(), base.height());
    canvas.loop_count = 2;
    let frames = [
        FrameInput::new(base, 120),
        FrameInput {
            x: 1,
            blend: true,
            delay: Delay::Fraction { numerator: 1, denominator: 24 },
            disposal: Disposal::Previous,
            ..FrameInput::new(badge, 0)
        },
    ];
    encode_animation(&canvas, &frames, &Options::default(), &Limits::default())
}
```

The first frame fills the canvas and serves as the default image. To
supply a separate poster, call
`encode_animation_with_poster(&canvas, poster, &frames, &options, &limits)`.
The first animation frame may then cover a smaller area. The original
poster is still available through `decode`. Run the
[animation example](../examples/animation.rt) with
`bazelisk run //lib/media/examples:animation`.

`AnimationDecoder::new(bytes, &limits)?` validates the envelope and frame
controls. `has_poster()` reports whether the default image is separate.
`next_frame()?` returns a borrowed composited RGBA8 canvas. Each frame
decompresses on demand, using the shared palette, alpha table and
interlace method. A failed frame leaves the cursor and canvas unchanged.
`reset()` rewinds the compressed stream. `frame_count()` and `frame_index()`
count only the animation frames.

- `blend: false` replaces every covered pixel. `true` draws the source
  over the preceding canvas using straight alpha.
- `Disposal::Keep` leaves the result. `Background` clears to transparent
  black. `Previous` restores the affected rectangle before the next
  frame and acts like `Background` on the first frame.
- `Delay::Fraction` retains the original 16-bit numerator and denominator
  in seconds. A zero denominator means 100. `duration_ms` is rounded to
  the nearest millisecond. A millisecond delay that cannot be encoded
  exactly as a PNG fraction returns `Error::BadOptions`.
- A positive `loop_count` gives total plays up to 2,147,483,647.
  Zero requests infinite playback.

See the [PNG animation controls](https://www.w3.org/TR/png-3/#11acTL)
and [frame semantics](https://www.w3.org/TR/png-3/#11fcTL).

## Caveats / Unsupported

| Input | Supported bits per sample |
| --- | --- |
| Grayscale | 1, 2, 4, 8, 16 |
| Indexed | 1, 2, 4, 8 |
| RGB, grayscale with alpha, RGBA | 8, 16 |

Decoding returns eight bits per channel. The still encoder supports RGBA8
or indexed PNG. Animation encoding uses RGBA8. Each sequence decoder
borrows the complete compressed file and streams its frames. It never
schedules playback or applies a minimum delay. The codec omits
color management and ancillary metadata preservation. Use the [image pipeline](../README.md)
for ICC and EXIF. Scratch limits apply to codec scanlines and staging
buffers separately from the compression library's workspace.

Run `bazelisk test //lib/media/png/... //lib/media/examples:frames_test`.
The independent Python test exercises 90 combinations of size, sample layout
and interlacing and reads the encoded output with zlib.
