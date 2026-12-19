# rattle_latex_geometry

Place a three-row fraction inside a wider terminal block. Its baseline
is row one, so shifting its top to row four aligns it with row five in
the parent. All coordinates are zero-based display cells.

```rattle
#![dialect(Rust)]
use rattle_latex_geometry::{align, center, fits};

fn main() -> Result<(), String> {
    let columns = 8;
    let width = 3;
    if !fits(0, width, columns) { return Err("Formula is too wide.".into()); }
    let x = center(width, columns);
    let y = align(3, 1, 8, 5).ok_or("Formula does not fit on this baseline.")?;
    assert_eq!((x, y), (2, 4));
    assert_eq!(align(4, 1, 8, 6), None);
    assert!(!fits(usize::MAX, 1, usize::MAX));
    Ok(())
}
```

Add `//lib/latex/geometry:rattle_latex_geometry` and `@rattle//library/std`
to your binary. For complete expressions use the [terminal renderer](../README.md).

## Contracts

- `fits(start, span, extent)` checks containment without wrapping at the
  machine-word limit. A zero-length interval can start at the end.
- `center(span, extent)` requires `span <= extent`. An odd spare cell goes
  on the right.
- `align(rows, base, height, baseline)` requires each baseline to be inside
  its own block. It returns the exact top row or `None` if the ascent or
  descent cannot fit.

Run `bazelisk test //lib/latex/geometry:geometry_test`. The
[checked functions](src/lib.rt) operate on integer dimensions.

## Caveats / Unsupported

Callers must validate the stated preconditions. These functions cannot
measure Unicode text or determine whether a terminal displays a glyph
in the expected number of cells. Pixel bounds have a
[separate contract](../image/geometry/README.md).
