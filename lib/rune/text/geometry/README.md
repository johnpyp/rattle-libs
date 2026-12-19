# Rune selection and glyph bounds

Select across a line break in a [text layout](../README.md). The selected
range is measured in UTF-8 bytes and covers `é`, the newline and `B`.
The two visible letters occupy different lines.

```rattle
#![dialect(Rust)]
use rune_text::{Layout, TextStyle};

fn main() {
    let text = Layout::new("Aé\nBC", TextStyle::new(18., 400.), None);
    let boxes = text.selection(1..5);
    assert_eq!(boxes.len(), 2);
    assert!(boxes[0].y < boxes[1].y);
    assert!(text.selection(3..3).is_empty());
    assert!(!text.rasterize(2.).is_empty());
}
```

Use `//lib/rune/text:rune_text` and `@rattle//library/std` with
`cc_deps = []` and `proved = False`. The parent package alone can import
`rune_text_geometry`.

## Contracts

[Checked interval arithmetic](src/lib.rt) returns the exact nonempty
intersection of a selection and a line. Empty or reversed ranges yield
`None`. The glyph-mask helper accepts dimensions from 1 through 4,096
pixels and adds six columns and five rows for the ink guard, fractional
placement and rounding. Run `bazelisk test //lib/rune/text/geometry:geometry_test`.

## Caveats / Unsupported

The proofs cover integer intervals and padded dimensions. The caller
handles UTF-8 boundaries and graphemes. Pango determines the visual
rectangles, which can split within a bidirectional line. Font selection,
native rendering and the mapping from logical coordinates to pixels
remain outside the proofs.
