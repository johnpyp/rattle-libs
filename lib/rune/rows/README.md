# Rune row extents

```rust
use rune_rows::RowExtentIndex;

fn transcript() -> RowExtentIndex {
    let mut rows = RowExtentIndex::with_gap(10_000_000, 24.0, 2.0);
    rows.set_extent(2, 48.0);
    rows
}

fn main() {
    let rows = transcript();
    let camera = rows.offset_of(9_999_990) + 0.25;
    for i in rows.visible_range(camera, 100.0) {
        let local = (rows.offset_of(i) - camera) as f32;
        println!("row {i} begins at {local}");
    }
}
```

Run [the complete example](examples/transcript.rt) with `bazelisk run //lib/rune/rows:transcript`. Check it with `bazelisk test //lib/rune/rows:transcript_test`.

The visible range starts at row 9,999,990 and contains four rows. The first starts at −0.25 points relative to the viewport. Subtract the camera origin before converting to `f32` to keep that precision.

Depend on `//lib/rune/rows:rune_rows` for the index. The [runtime's feed example](../runtime/examples/feed.rt) uses it internally.

## Measurements and edits

`RowExtentIndex` stores runs of equal or default extents in an order-statistic tree. Each subtree tracks how many rows still inherit the default. An untouched ten-million-row list uses one inline run. Explicit heights stay fixed when the estimate changes.

| Operation | Use |
| --- | --- |
| `set_extent(i, h)` and `clear_extent(i)` | Install a measurement or return to the estimate. |
| `set_default_extent(h)` and `set_gap(g)` | Change inherited heights or all inter-row gaps without visiting every row. |
| `offset_of(i)` and `visible_range(y, h)` | Map indices to offsets and a camera to a half-open row range. |
| `prepend_default(n)` and `splice(range, items)` | Insert history or replace a section while retaining other measurements. |
| `invalidate_generation()` and `first_stale_in(range)` | Keep old positions as estimates and find stale blocks to measure next. |

To anchor a reader during a prepend, record the first visible message's identity and its offset relative to the viewport. After inserting, find that message's new index. Set the new camera to its new offset minus the saved relative offset.

Adapted from Anomaly Rune's `rune-el` extent index at `95bb1eb0` under the [MIT license](../LICENSE).

## Caveats / Unsupported

- The index knows sizes and positions. Your application owns row identity, content and measurement policy.
- Wide coordinates still have finite precision. Very large totals and nonintegral extents can round.
- [Overscan bounds](bounds/README.md) have checked contracts. The tree, floating-point queries and rebalancing use executable tests.
