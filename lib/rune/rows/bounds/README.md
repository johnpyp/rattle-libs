# Rune row window bounds

```rust
use rune_row_bounds::window;

fn main() {
    let (first, end) = window(8, 12, 14, 3);
    println!("build rows {first}..{end}");
}
```

Run [the complete example](examples/overscan.rt) with `bazelisk run //lib/rune/rows/bounds:overscan`. Check it with `bazelisk test //lib/rune/rows/bounds:overscan_test`.

The visible indices 8 through 11 expand by three rows on each side. In a list of 14, that produces the half-open range `5..14`. The upper edge stops at the end of the list.

This helper is private to [Rune runtime](../../runtime/README.md). The example runs inside the helper's own Bazel package. Applications call `.virtual_rows(...)` or `.virtual_columns(...)` and set `.virtual_overscan(n)`.

## Checked contracts

For **all** machine-sized inputs, `window(start, end, count, extra)` returns `first ≤ last ≤ count`. For a valid incoming range the result contains that range and extends each side exactly to the requested overscan or the list edge, whichever comes first. The private `extend` requires an end within bounds, which `window` establishes by clamping first.

The implementation clamps a stale end to the new count and the start to the revised end. It compares against the remaining capacity before adding. This keeps `usize::MAX` overscan safe.

Run `bazelisk test //lib/rune/rows/bounds:all`. See [contracts](src/lib.rt), [definitions](specs/Lib.antt), [proofs](proofs/Lib.antt) and [mutations](mutations.txt).

## Caveats / Unsupported

A stale input has an ordering and upper-bound guarantee. The exact extension contract assumes a valid visible range. The proof does not establish that a viewport calculation identified the correct rows. The [extent index](../README.md), runtime and example have separate executable tests.
