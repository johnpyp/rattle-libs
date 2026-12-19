# Rune runtime

```rust
use rune_runtime::{Cx, El, Env, Runtime, col, text};

fn feed(_: &Option<usize>, _: &mut Cx<Option<usize>>) -> El<Option<usize>> {
    col()
        .key("feed")
        .role("list")
        .focus_group()
        .w_full()
        .h_full()
        .virtual_rows(
            10_000_000,
            24.0,
            |_, i| format!("line-{i}"),
            |_, i| {
                text(format!("Message {i}"))
                    .h(24.0)
                    .focusable(true)
                    .on_press(move |selected| *selected = Some(i))
            },
        )
}

fn select_last() -> Runtime<Option<usize>> {
    let mut rt = Runtime::new(None, feed, (240.0, 120.0), Env::default());
    rt.frame(0.0);
    rt.scroll_to_row("feed", 9_999_999);
    rt.frame(0.0);
    let (x, y) = rt.find("line-9999999").unwrap();
    rt.pointer_down(x, y);
    rt.pointer_up(x, y);
    rt.frame(0.0);
    rt
}

fn main() {
    let rt = select_last();
    println!("selected {:?} from {:?}", rt.state, rt.visible_rows("feed"));
}
```

Run [the complete example](examples/feed.rt) with `bazelisk run //lib/rune/runtime:feed`. Check it with `bazelisk test //lib/rune/runtime:feed_test`.

The view describes a feed of ten million messages. The runtime mounts five visible rows and up to three neighbors at either side. At the bottom edge that leaves at most nine elements including the container. The click resolves against the current drawn position and updates the application's selected index.

Depend on `//lib/rune/runtime:rune_runtime` and `@rattle//library/std`. Final binaries and tests set `cc_deps = []` for native text dependencies. For a managed Linux window and offscreen scripts, see [Rune apps](../README.md).

## Build and drive a view

1. Return an `El<S>` from `fn(&S, &mut Cx<S>)`. Build a tree with `row`, `col`, `grid`, `block`, `text`, `rich_text`, `text_input`, `image` and `canvas`. Use `.layout(|style| ...)` for direct access to [layout properties](../layout/README.md).
2. Call `frame(0.0)` before querying geometry. Each subsequent `frame(seconds)` advances the logical clock. `next_wake()` gives the next requested delay. Also wake on host input and queued work.
3. Send logical-coordinate `Event` values to `event`. Route effects from `take_effects` to the owning surface. `display_list` retains the most recent draw. `App` in the facade handles all three steps.
4. Update state in handlers or via `runtime.update`. If you mutate `runtime.state` directly, call `invalidate()`. Use `cx.handle().update(...)` for cross-thread delivery. Check the result when a dropped update would matter. The nonblocking per-window queue holds 256 callbacks.

## Identity and input

Keys are local to siblings. A keyed child follows reordering under the same parent. A positional child follows its index. Give test targets unique IDs when possible, or use a scoped path such as `switch/knob`. `find` returns the center of visible bounds. `rect` includes transforms. `presented` also reports elements completing an exit.

`on_preview` visits ancestors first. Unclaimed input bubbles from the target through `on_event`. A captured drag keeps its target even outside its bounds and loses it when that target disappears. `Tx` exposes the owning button, local pointer, grapheme hit, title, clipboard and focus effects. Use `focus_trap(true)` on modal roots, `autofocus(true)` on the preferred control and `focusable(true)` for keyboard navigation.

`text_input(&s.draft, |s: &mut State| &mut s.draft)` binds a `TextEdit` to one field. Selection, preedit, additional carets, rich marks and hit testing share a text shape. Set `password(true)` on sensitive editors. Inspection and accessibility omit password values even when revealed. Explicit screenshots still contain whatever is visible.

Use `on_drag` for pointer phases, local positions, velocity, click count and cancellation. `on_long_press` uses the same clock as layout. `on_middle_press` and `on_double_press` provide button-specific handlers. `on_shortcut(Keybind::new("mod+s"), ...)` dispatches inside the focus scope, with the nearest control offered the key first. Enable `.window_shortcuts(true)` on a menu bar to try its declared bindings after the focused path declines, within the active modal scope. Use `.on_alt_tap(...)` for a standalone Alt release. A chord, loss of window focus or a control consuming the key cancels it. `tx.shortcut_origin()` reports the prior keyed focus during these activations, allowing a menu to return focus on exit. The Linux convention for `mod` is Control.

A handler normally requests a fresh view. Use `tx.live_only()` for changes to live values and `tx.repaint()` for a new canvas draw with unchanged layout. These requests leave other handlers' pending invalidations intact. Use `canvas_with_live(&revision, draw)` with `LiveRev::bump()` to redraw from a source that changes independently of UI events.

Use `cx.focus_within("card")` for a card that stays open while one of its controls has keyboard focus. A `.keeps_focus(true)` toolbar button leaves the current field active on pointer presses. An unclaimed single-line submit can bubble to the parent. Use `tx.focus("editor")` even when the editor mounts or becomes enabled in the next view.

Register a fresh `Rc<RefCell<T>>` with `el.retain_local(&cell)` for a control's private presentation state. Reconciliation swaps in the previous contents at the same key, slot and type. This lets a drag or a fade survive unrelated view updates. Keep durable data and externally shared state in your window's model.

An `El::scroll_chrome` driver receives a `ScrollArea` with current limits, offsets and rectangle, followed by `ScrollInteraction` on the same logical clock. Its hit region has priority over scrolling children. Outside that region the child controls keep ordinary focus and capture behavior. The [Kit scroll bars](../kit/src/scroll_bar/README.md) implement this interface.

A canvas can expose the *meaning* of the current viewport, even for a chart
or table with no single text layout. Use `.accessible_text_with(|state|
state.visible_text())` with a function returning `Option<String>`. The reader
requests this text after paint. No projection runs on ordinary frames without
a reader. Return `None` for private input. The alternative is read-only,
without glyph coordinates. Native input fields keep their own privacy policy.

For a custom text surface, use `.render_text` to decorate the measured layout of a passive label. Canvas editors can provide `.ime_area`, `.accessible_text` and `.on_text_selection` for the same visible projection. `.on_accessible_press` exposes an assistive action independently of pointer capture. During a drag, `drag.repeat_after(delay)` requests one more move at the same position. Re-arm while an edge needs to keep scrolling. Custom motion should respect `cx.reduced_motion()`.

Use `.drag_out(|s| Some(DragItem::new().file(&s.export)))` to export a local file through the [native X11 host](../host/README.md#drag-files-on-x11). The offer runs after the left button travels more than eight logical points by default. Set the distance with `.drag_threshold(points)`. Returning `None` preserves a normal press. A headless window records the offer in `drag_out` without contacting the desktop.

## Navigate a list or form

In the feed example, Tab enters the visible rows, End focuses the last message and Enter presses it. The [example test](examples/feed.rt) exercises that route and the pointer route. A `.focus_group()` has one Tab stop for its items. Use `.focus_group_item(false)` on an independent action such as Close. A nested button inside a focusable row is already independent.

- Arrow keys, Home and End move between enabled items. Horizontal arrows follow reading direction. `.focus_group_axis(...)` and `.focus_group_wrap(...)` override the role defaults. Lists, trees and grids stop at their ends.
- On entry, a visible `.focus_group_active(key)` takes priority over `.focus_group_memory(true)`, then selected or checked state and finally the first eligible member. `.focus_selected(bool)` gives keyboard selection its own state. Use `.on_focus_group_move(...)` to observe the new index and key. Tabs and radios press on movement by default. A group with `.focus_follows()` also tracks app-driven selection changes while it owns focus. Use `.no_focus_follows()` for manual activation.
- Menus, listboxes, lists, trees and tab lists support case-insensitive type-ahead. Type the same letter to cycle. To include unmounted rows, add `.virtual_row_labels(|state, i| Cow::Borrowed(&state.labels[i]))` after `.virtual_rows(...)`. Labels can be scanned linearly, so keep this callback cheap.

Use `.default_button()` on the form's primary action. Return reaches it after the focused editor and shortcuts decline. A focused `.press_on_return()` control wins over the default. Space activates the focused control. A modal keeps activation and paging inside its own scope.

While a field displays a preedit, raw key events stay with the input method. Enter and Escape also keep their corresponding repeats and releases after a commit or cancellation. Custom editors can publish `.ime_area(rect).ime_composing(active)`. If a host intercepts keys before `Runtime::event`, call `take_ime_key(&event)` first and stop on true. Rune's application and headless hosts already do this.

For unclaimed Page Up, Page Down, Home and End, Rune looks for an overflowing vertical view around focus, then around the pointer, then in tree order. A view keeps ownership at either edge. Pages cover 90% of the viewport left visible by sticky headers. A focused horizontal-only view pages along its own axis.

## Pin headings and open a menu

[Field notes](examples/journal/main.rt) uses the same view in a native window and a deterministic headless driver. Scroll between days, open a sighting to reveal its description, then filter the journal by habitat.

```sh
bazelisk run //lib/rune/runtime:journal
bazelisk run //lib/rune/runtime:journal -- --scene menu --dark --snap /tmp/journal.png
bazelisk test //lib/rune/runtime:journal_test
```

The toolbar clips its children. Its filter button calls `.portal(MENUS, menu)` to lay out the menu inside a window-sized sibling marked `.overlay_target(MENUS)`. Use `OverlayTarget::new("menus")` for a named target and `OverlayTarget::owned(name)` for a dynamic one.

- Target coordinates, clipping, painting and hit testing follow the host. Key paths, event bubbling, disabled state and focus ownership follow the author. The inspector reports both `parent` and `visual_parent`. The accessibility tree reports a logical `owner` when it differs from the visual parent.
- `.modal(true, close)` confines focus and handles outside presses and unclaimed Escape. `.on_escape(...)` also works without a trap. `.escape_band(EscapeBand::POPOVER)` prioritizes dismissal inside the active scope.
- `.sticky_top(inset)` follows the closest vertical scroll viewport until the parent's inner bottom pushes it away. `sticky_top_showing(points)` leaves a strip visible even when the element changes height. `sticky_bottom` handles footers. Combine these with `sticky_left` or `sticky_right` in a two-axis `scroll_xy()` viewport. Horizontal edges mirror in RTL unless you call `unmirrored()`.
- `.stuck_shadow(shadow)` fades in during the first eight points of displacement. `.stuck_fade(lead, span)` fades a pinned title's first child as the next title approaches. A child can use `.stuck_reveal(span)` to appear as the header pins. `ElementInfo::stuck_xy` exposes actual displacement.
- For a vertical virtual list, supply `.virtual_sticky_headers([0, 50, 100])` or `.virtual_sticky_header_levels([(0, 0), (1, 1), (24, 1), (50, 0)])`. The active path stays mounted even far outside the visible band. A sibling header displaces its predecessor. A new outer section displaces the whole nested group.

## Reveal streamed text

Use `text(message).key("answer").reveal(0.16)` for a word at a time or `.reveal_graphemes(0.16)` for unspaced text. Fade duration is in seconds. The first frame, recycled virtual rows and replaced text appear whole. Appended content and new paragraphs enter in authored order. Zero settles a pending reveal. A negative duration suspends prefix tracking until a positive duration returns.

The entire string stays available for selection, measurement and accessibility. Only painted ink and decorations fade. `runtime.reveal_caret("answer")` returns the trailing caret of the last started cluster in logical window points. A container can follow its last visible paragraph. Pass `&Live<[f32; 4]>` to `.reveal_caret_into(...)` for a moving indicator without rebuilding the view.

Use `runtime.set_reveal_fps(30.0)` to limit wake requests when only text fades are running. Zero uses display cadence. Reduced motion drops the stagger and limits new fades to 150 ms. `.time_scale(0.0)` pauses a subtree's scene and reveal tracks. Nested scales multiply. Input, scrolling and growth keep the window clock.

## Streamed rows

A column with `.growth(GrowthSpec::default())` tracks the measured height of each direct row. Give each row a stable key. `.streaming(true)` paces incoming text at a feathered edge. `.arrives_whole()` gives a complete message one glide. Use `.fold_glide(spring)` and `.fold_feather(points)` on a disclosure. The first frame, recycled virtual rows and reduced-motion updates start at their measured sizes.

The [timeline example](../examples/timeline.rt) uses `ScrollSpec::stick_bottom()` to follow only when the reader is already at the end. Add `.scroll_anchor()` for an ordinary vertical viewport. The first visible keyed row then stays still when rows above it resize or move. `.no_scroll_anchor()` excludes a loading indicator or disables anchoring on a list. Virtual lists automatically retain a surviving visible key within their mounted range. Use `.scroll_anchor_off_top()` to show new prepends immediately at the start.

Read `tx.scroll_offset()` during dispatch. Use `.on_size_if` and `.on_scroll_if` for size and location changes after layout. `tx.scroll_to_row("log", index)` aligns a virtual row to the viewport start. `tx.reveal_row("log", index)` moves only as far as needed to show the row below its pinned headers. Both requests resolve against the next mounted list. Keyboard focus also accounts for pinned headers, footers and frozen columns.

For a popup driven by an editor, set `.keeps_focus(true)` on its list and rows. `.on_outside_event(...)` receives a pointer press or wheel outside the top eligible surface. Return `true` to consume it or `false` to let the underlying control receive it. Treat a separate trigger as part of the popup with `.exclude_outside("trigger")`. This leaves keyboard focus and modal boundaries under the window's control.

Observe scroll thresholds with `on_near_top`, `on_at_bottom`, `on_scroll_tail_gap` or `on_far_from_bottom`. They report once after layout and then only on crossings. A handler ending in `_if` can return false to skip the view update. `on_growth_settled` reports once after the moving edge disappears. `tx.scroll_to_bottom("log")` resumes following a sticky list.

## Changes between frames

The runtime reuses recorded commands for unchanged branches by default. A display list still describes the whole frame, including any overlapping siblings. Each visible canvas, custom text renderer and scroll decoration keeps receiving its paint callback. A window driven only by a [live revision](../state/README.md) can skip placement as well.

Read `runtime.paint_reuse()` for the last recording's branch, node and command counts. Use `runtime.set_retained_paint(false)` to compare against a fresh recording. Run `bazelisk run //lib/rune/runtime:recording` for a [50-row example](examples/recording.rt) that measures frame production before rasterization. See [CPU damage](../paint/README.md) and [GPU damage](../gpu/README.md) for applying that list to a retained target.

- `.motion(curve)` animates geometry down the subtree and the element's own appearance. `.transition(...)` keeps a removed element visible briefly without retaining its input handlers. `set_reduced_motion` delegates motion policy to the [scene](../motion/README.md).
- `.live_text` updates a fixed label, `.live_text_reflow` remeasures it, and property bindings update presentation without rebuilding the view. Use [tracked values](../state/README.md) to observe branch changes.
- `.virtual_rows` and `.virtual_columns` measure a moving range around the camera. Keep an estimate in logical points. Bump `.virtual_rows_version(...)` after a wholesale replacement or reordering to reset positional measurements. Scroll-only remounts reuse authored elements and callbacks.
- Use `.virtual_reveal(active)` to reveal a selected row on mount, index changes and version changes. It leaves a manual scroll alone on ordinary redraws. `.virtual_row_extents(|i| ...)` seeds optional per-row estimates once, including appended rows. This costs a linear pass over the hints without building off-screen views. Omit it for uniform rows. Change the version when replacing existing hints.
- `.on_virtual_hover(|s, row, tx| ...)` reports enabled rows on pointer motion and clears the preview on leave or unmount. Wheel scrolling under a stationary pointer preserves the preview. Use `tx.live_only()` for a live readout that does not need a new view.
- `.live_width`, `.live_height`, `.animated_width` and `.animated_height` reflow siblings without extra view commits. `.animated_height_auto(open, curve)` clips a disclosure during motion, then restores its intrinsic size when open.
- `.live_range_value` updates the exposed accessible target directly. `.live_text_color`, `.live_border`, `.live_shadow` and `.live_gradient` update paint.
- `snapshot` captures the visual tree and semantic tree for explicit inspection. `accessibility_tree` is scoped to exposed controls and the active modal. Accessibility selections use UTF-16, text layout queries use UTF-8 bytes.

## Caveats / Unsupported

- Command reuse is bounded to 32,768 stored commands and branches of up to 256 nodes. Trees larger than 16,384 nodes record afresh. Interactive editors, sticky elements, live bindings, nonidentity local transforms and changing masks can still reuse eligible descendants.
- The viewport, clock, input dispatch and outputs are host responsibilities. This library opens no native resources for input or window management.
- Virtual rows outside the mounted range have no live control identity. Keep persistent row state in the application model. Keyboard moves across mounts require one virtual list in the group, stable row keys and one focusable member per eligible row. Mixed groups navigate mounted controls. A move probes at most 64 rows, or 16 candidate rows for type-ahead. The source key and active modal are checked again before focus moves.
- Portals share a window. A missing or cyclic target falls back to the window root. A duplicate target uses the last declaration. Check `portal_warnings()` when debugging host identities.
- Virtual section pinning applies to vertical lists. Visible row ranges include partially covered rows. Sticky effects follow the current scroll position and leave layout unchanged.
- Reveals apply to passive text. Inputs keep their own cursor and privacy rules. A shaped ligature follows its first byte. Returning keys can resume from a bounded history of 64 detached tracks, each with at most 4,096 pending units. Detached history keeps timing and prefix fingerprints without the original strings.
- Growth stacks are non-wrapping vertical flex columns. Visual motion uses a bottom-edge mask. Seam joining, offscreen fold staging and platform-specific shader effects are outside this implementation. Anchoring needs a surviving key. For large prepends outside a virtual list's mounted band, preserve the index in your model and call `scroll_to_row`.
- Runtime bindings are scoped to this window. Use the optional [Linux activation package](../activation/README.md) for explicitly registered global shortcuts.
- The geometry in `Cx` describes the preceding frame. Pointer handling uses the committed scene. Shape clipping can make a point inside a bounding rectangle miss its target.
- [Row window arithmetic](../rows/bounds/README.md) has checked contracts. The complete view, event and scene runtime is tested separately.
