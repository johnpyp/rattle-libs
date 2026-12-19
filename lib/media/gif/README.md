# rattle_gif

Use `//lib/media/gif:rattle_gif` and `@rattle//library/std` for still GIFs
or animations. The decoder lends a fully composited canvas for each frame.
A changing badge can occupy one pixel in the file and still appear over
the entire base image when displayed.

```rattle
#![dialect(Rust)]

use rattle_gif::{
    Animation, AnimationDecoder, Disposal, FrameInput, Limits, Options, Pixels, Result,
    encode_animation,
};

fn main() -> Result<()> {
    let limits = Limits::default();
    let blue = Pixels::from_rgba(3, 1, [0, 0, 255, 255].repeat(3), &limits)?;
    let mark = Pixels::from_rgba(1, 1, vec![255, 255, 0, 255], &limits)?;
    let mut flash = FrameInput::new(&mark, 40);
    flash.x = 1;
    flash.disposal = Disposal::Previous;
    let frames = [FrameInput::new(&blue, 120), flash];
    let mut canvas = Animation::new(3, 1);
    canvas.loop_count = 2;
    let file = encode_animation(&canvas, &frames, &Options::default(), &limits)?;

    let mut player = AnimationDecoder::new(&file, &limits)?;
    assert_eq!(player.frame_count(), 2);
    assert_eq!(player.animation().loop_count, 2);
    assert_eq!(player.next_frame()?.unwrap().pixels, &blue);
    let lit = player.next_frame()?.unwrap();
    assert_eq!(&lit.pixels.rgba()[4..8], &[255, 255, 0, 255]);
    assert_eq!(lit.duration_ms, 40);
    assert!(player.next_frame()?.is_none());
    player.reset();
    assert_eq!(player.frame_index(), 0);
    Ok(())
}
```

## Pick a reading mode

- `probe(bytes, &limits)?` inspects the first image descriptor and reports
  logical canvas dimensions. `decode(bytes, &limits)?` returns the first
  displayed canvas. Neither needs to decode later frames.
- `AnimationDecoder::new` scans frame boundaries, checks count and total
  rectangle budgets and records the requested loop count. Each call to
  `next_frame()?` advances by one displayed frame. Clone `pixels` only to
  retain a frame past that borrow. A failed frame leaves the cursor intact.
- The application decides when to present a frame, honor `user_input` and
  replay it. A positive loop count includes the first pass. Zero requests
  infinite playback. `reset()` starts a new pass.

## Write a still or a sequence

`encode(&pixels, &options, &limits)?` uses a global palette. For a sequence,
each rectangle gets its own local palette. `Options { colors: 64, dither: true }`
uses the shared [quantizer](../palette/README.md). Alpha under 128 becomes
transparent. Other pixels become opaque. Transparent samples skip the draw,
so a transparent patch cannot erase an earlier opaque sample.

`icc_profile(bytes, &limits)?` reads the optional ICC application extension
before the first image. For tagged output, pass `Some(profile)` just before
the limits argument to `encode_with_profile` or `encode_animation_with_profile`.
This writes the profile once without converting pixel values.

## Caveats / Unsupported

GIF87a and GIF89a input support interlacing, global and local palettes and
keep, background and previous disposal. The background is transparent black
for frames with transparency or without a global palette. Plain-text
extensions are skipped. The GIF89a encoder accepts durations in multiples
of 10 ms through 655,350 ms and loop counts through 65,536. It does not
preserve arbitrary extensions, partial alpha or more than 256 palette entries.

See [source notices](../NOTICE.md) and [Bun's MIT license](../LICENSE.bun).
