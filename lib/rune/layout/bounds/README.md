# Rune layout bounds

```rust
use rune_layout_bounds::{Probe, cache_slot, cell_range, span, words};

fn main() {
    let (first, end) = cell_range(-14, 27, -20);
    let occupancy = words(span(end - first), span(5));
    println!("columns {first}..{end} use {occupancy} words over five rows");
}
```

Run [the complete example](examples/occupancy.rt) with `bazelisk run //lib/rune/layout/bounds:occupancy`. Check it with `bazelisk test //lib/rune/layout/bounds:occupancy_test`.

Shifting signed lines −14 and 27 by the minimum line −20 gives columns 6 through 46. Five rows of 41 columns require four 64-bit words.

This helper is private to [Rune layout](../README.md). The example lives in the same Bazel package and calls its public functions. Applications use `//lib/rune/layout:rune_layout`.

## Checked contracts

- `span` keeps a positive span up to 4,096 tracks and clamps larger requests. Zero becomes one.
- `signed_interval` constrains implicit grid lines to −4,096 through 4,096 while retaining a strictly positive interval. `cell_range` shifts by the supplied minimum and keeps the half-open range within the bounded grid.
- `words` requires both dimensions at most 4,096. The example enforces those limits with `span`. The result holds all requested cells with fewer than 64 unused bits.
- `cache_slot` maps the four width and four height probe classes to 16 distinct slots.

Run `bazelisk test //lib/rune/layout/bounds:all`. See [contracts](src/lib.rt), [definitions](specs/Lib.antt), [proofs](proofs/Lib.antt) and [mutations](mutations.txt).

## Caveats / Unsupported

The proofs establish these arithmetic contracts. The caller still supplies the appropriate minimum, dimensions and probe classes. Grid placement, allocation success, cache invalidation and floating-point measurement are outside this proof. The runnable example is covered by its test.
