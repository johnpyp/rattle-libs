# Pixel regions

```rattle
use rattle_pixels::{contains, pitch, row_offset};

fn main() {
    let stride = pitch(640).unwrap();
    assert!(contains(640, 480, 40, 12, 600, 468));
    let first = 12 * stride + row_offset(640, 40, 600).unwrap();
    assert_eq!(first, 30_880);
    assert_eq!(stride, 2560);
}
```

Use `//lib/media/pixels:rattle_pixels` to validate image rectangles and
packed RGBA8 rows before handing them to a display driver. This crate
allocates nothing and has no platform dependency. Run
`bazelisk test //lib/media/examples:frames_test` for the
[standalone consumer](../examples/frames.rt).

The example starts at pixel (40, 12) of a 640 × 480 frame and updates the
remaining 600 × 468 rectangle. Its first byte is at offset 30,880.
The pitch is the byte distance between successive row starts even when
the update covers only part of a row.

## Refuse invalid dimensions before allocating

```rattle
use rattle_pixels::{fits, pitch, rgba_len, row_offset};

fn main() {
    assert_eq!(rgba_len(640, 480, 400_000), Some(1_228_800));
    assert_eq!(rgba_len(640, 480, 300_000), None);
    assert_eq!(pitch(0), None);
    assert_eq!(pitch(536_870_912), None);
    assert_eq!(row_offset(32, 29, 3), Some(116));
    assert_eq!(row_offset(32, 29, 4), None);
    assert!(!fits(1, usize::MAX, 640));
}
```

## Guarantees

`bazelisk test //lib/media/pixels:all` checks totality and the contracts on the
actual calculations. `fits` proves the mathematical end position lies within
the interval without adding machine integers that could overflow.
`row_offset` uses the stride established by `pitch` to discharge the private
row calculation’s precondition. A successful result leaves room for the
entire requested run, and the pitch fits a positive signed 32-bit integer.

## Caveats / Unsupported

Only nonempty, half-open rectangles and tightly packed four-byte pixels are
supported. Compare the actual backing buffer length against `rgba_len`, which
proves the exact byte count, pixel budget and signed allocation bound. The
proofs cover these coordinates and byte calculations. Driver correctness
and native buffer lifetimes are outside those guarantees.
