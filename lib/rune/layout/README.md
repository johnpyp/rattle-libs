# Rune layout

Give a sidebar 128 logical points and let the neighboring panel take the remaining width.

```rattle
#![dialect(Rust)]

use rune_layout::compute_leaf_layout;
use rune_layout::prelude::*;

fn grid(width: f32) -> LayoutStyle {
    let mut style = LayoutStyle::default();
    style.set_width(length(width));
    style.set_grid_column_tracks(&[GridTrack::fixed(128.0), GridTrack::fr(1.0)]);
    style.set_gap(16.0, 0.0);
    style
}

fn panel(store: &mut LayoutStore, key: u64, index: u32) -> (SlotId, bool) {
    let mut style = LayoutStyle::default();
    style.set_height(length(48.0));
    let mark = store.begin_children();
    store.sync_node(key, index, style, None, false, mark, false)
}

fn main() {
    let mut store = LayoutStore::new();
    store.begin_commit();
    let (sidebar, left_dirty) = panel(&mut store, 10, 1);
    let (content, right_dirty) = panel(&mut store, 11, 2);
    let mark = store.begin_children();
    store.push_child(sidebar);
    store.push_child(content);
    let changed = left_dirty || right_dirty;
    let (root, _) = store.sync_node(1, 0, grid(480.0), None, false, mark, changed);
    store.finish_flatten();

    store.compute_layout(root, Size::MAX_CONTENT, |input, _, style| {
        compute_leaf_layout(input, style, |_, _| Size::ZERO)
    });
    let panel = store.box_layout(content);
    assert_eq!((panel.x, panel.w, panel.h), (144.0, 336.0, 48.0));
}
```

Run [the resizing example](examples/sidebar.rt) with `bazelisk run //lib/rune/layout:sidebar`. On a 480-point row, the content starts at 144 and takes 336 points. At 720 points it grows to 576. The [executable test](examples/sidebar.rt) checks both geometries and verifies that repeating the first layout computes zero nodes.

Depend on `//lib/rune/layout:rune_layout` and `@rattle//library/std`. The [prelude](src/prelude.rt) contains geometry, styles, length helpers and the retained store. Import `rune_layout::compute_leaf_layout` for measuring leaves.

## Building and updating a tree

A `LayoutStore` owns all slots, caches, boxes and solver scratch for a tree. Keep it between frames.

1. Call `begin_commit()`. Assign a stable, unique `u64` key to each logical node. The separate `u32` node index identifies that node in the caller's current frame.
2. Submit children before their parent. For each node, save `begin_children()`, call `push_child(slot)` for its direct children in layout order, then call [`sync_node`](src/store/commit.rt). It returns the slot and a dirty flag. Pass the OR of the child flags to the parent. Leaves use an empty child list.
3. Call `finish_flatten()` to release unmounted slots. If you also need compaction, use `end_commit(&mut root, remap)` instead and update external slot references in the callback.
4. Call `compute_layout(root, available, measure)`. Read `box_layout(slot)` for coordinates relative to the parent, dimensions and insets. For track details, enable `set_retain_grid_info(true)` before the solve, then use `detailed_grid_info(slot)`.

For real text or image measurement, pass `Some(content_hash)` at sync time. The callback receives the current node index as context, plus constraints and style. Change the hash when the content or font metrics change, or force a remeasure. The callback runs synchronously on the caller's thread. A cached result can skip it entirely.

For a local style change, use `set_style_and_mark_ancestors(slot, style, ancestors)` with the affected ancestor slots. The root has none. For a complete view rebuild, reconcile the next commit with the same keys. [Cache tests](tests/cache_invalidation.rt) cover changes to content, children and parent constraints.

| Layout | Entry points and examples |
| --- | --- |
| Flex | `LayoutStyle::rune_base(FlexDirection::Row)`, grow, shrink, basis, wrapping and alignment. See [row and column cases](tests/flex.rt). |
| Grid | Column and row tracks, auto-fit, auto-fill, spans and dense placement. See [grid cases](tests/grid.rt). |
| Block | `set_display(Display::Block)` or `Display::FlowRoot`, collapsed margins, absolute and fixed descendants. See [block cases](tests/block_oof.rt). |
| Large trees | [Subtree layout and cache reuse](tests/store_cache.rt), [scroll culling](tests/fast_cull_hardening.rt) and [deep stacks](tests/deep_stack.rt). |

## Verification and origin

Run `bazelisk test //lib/rune/layout/...`. The [arithmetic library](bounds/src/lib.rt) has checked Rattle contracts for signed grid lines, half-open cell ranges, bounded spans, packed occupancy allocation and the 16 measurement buckets. The [AnTT proofs](bounds/proofs/Lib.antt) establish minimal word counts and unique bucket selection for distinct axis classes. [Mutation tests](bounds/mutations.txt) exercise both the executable rules and their specifications. The caller must supply bounded grid dimensions and the correct probe classes. The full floating-point solver and its callers are tested outside these proofs.

Ported to Rattle from Anomaly's `crates/rune-layout` at revision `95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415`. Copyright 2026 Anomaly. The [MIT license](../LICENSE) applies to the upstream code and tests. The solver has no external layout or windowing dependency.

## Caveats / Unsupported

- Layout consumes typed styles and measurements. The caller supplies text shaping, painting, hit testing and scrolling. There is no CSS parser or browser cascade.
- Grid dimensions are capped at 4,096 tracks per axis. Both Grid and Block are built in. This port has no separate Cargo feature combinations.
- `Size::NONE`, `Point::NONE` and `Rect::NONE` use optional `f32` coordinates. For another element type, use the generic `none()` constructors. Composite `ZERO` and `AUTO` constants cover the library's built-in scalar types.
- Rattle panics terminate execution. For recoverable failures use `try_compute_layout` and return `Err` from the measurement callback. The solver clears the transient stack and invalidates caches on failure. Some child boxes may already have changed. [Retry successfully](tests/regressions.rt) before using the geometry.
