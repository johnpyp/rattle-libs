# Find and select text

Use `Fold` for a quick search. It returns half-open UTF-8 byte ranges into the original string. Even when a match expands a ligature or ignores a combining mark, slicing the source gives the complete matched text.

```rattle
#![dialect(Rust)]

use rune_kit::Fold;

fn main() {
    let text = "Café · Cafe\u{301} · CAFE";
    let matches = Fold::default().find(text, "cafe");
    let words: Vec<&str> = matches.into_iter().map(|r| &text[r]).collect();
    assert_eq!(words, vec!["Café", "Cafe\u{301}", "CAFE"]);
}
```

[The notebook example](examples/search.rt) connects the search bar to a live document with independent text labels. Start it in a Linux window with Ctrl+F, Enter, Shift+Enter and Escape available. Use the capture flags to render the same app without a display.

```sh
bazelisk test //lib/rune/kit:rune_kit_test //lib/rune/kit:search_demo_test
bazelisk build //lib/rune/kit:search_demo
bazel-bin/lib/rune/kit/search_demo
bazel-bin/lib/rune/kit/search_demo --light --snap light.png
bazel-bin/lib/rune/kit/search_demo --dark --scene last --snap dark.png
```

## Search behavior

- Matching uses extended grapheme boundaries, canonical NFD decomposition, Unicode case folding and Rune's width and kana mappings. Plain `cafe` matches accented text. An accented query requires its accents. A match inside a compatibility ligature expands to the original grapheme once.
- Use `Fold::for_language("tr-TR")` or `Fold::for_language("az")` for dotted and dotless I. The default has no language dependency.
- `Fold::contains` trims a filter and accepts an empty filter. `find` and `FoldSearcher` preserve query whitespace and return no matches for an empty query.
- For a document with many rows, compile the query once with `FoldSearcher::new`. Reuse one `FoldScratch` per scan. `find_into` appends to a caller-owned vector. `for_each_match` streams ranges without a result vector. Each row is searched separately.

## Mount a find bar

Keep a `FindQuery` in each pane. The application owns the current match index and the searchable content. Pass a stable key, the current query and a typed accessor to `FindBar::new`. Supply a zero-based active index to `matches`. Recompute results on `on_change`, advance or go back in `on_step`, and return focus to the document in `on_close`. The example also binds Ctrl+F to reopen the bar.

Enter and Shift+Enter step forward and back. Escape closes the bar from its input or a focused accessory. The text editor retains IME confirmation and cancellation during composition. Use `on_enter` to override stepping and return `false` to pass both key events to the pane. Pointer steps keep input focus. A result count of zero disables both arrow buttons. A custom `status_text` replaces the readout, including an empty string to hide it.

A floating bar defaults to 340 points. `FindBarAppearance::Inline` fills the available width. Set `width(Some(points))` for a compact panel. Use `input_trailing` for an accessory, `option` for adjacent controls, and `FindBarStatusPlacement::InsideInput` to keep the count inside the field. Mount the optional `tooltip` at the window root. Configure editor budgets on `FindQuery::editor`.

## Select across labels

Keep a `SelectionState` per static document. Create a `SelectionGroup` on each view build, register its `text` and `label` elements in reading order, then pass their common parent to `build`. Double-click selects a word, triple-click selects a visual line, and Shift extends the anchor. Escape cancels an active drag or clears a completed selection. The group supports Ctrl+A and Ctrl+C. Clipboard writes are returned to the host as explicit effects.

- Use `SelectionRow::cell(true)` for a tab between adjacent cells. Empty labels between nonempty lines preserve blank lines. `uncopied` hides sorted byte ranges from clipboard output only. A `TextMark` retains the displayed content. Never include secrets in a selectable label.
- `on_change` receives a `SelectionChange`. Reading its transition or drag state requires no document copy. The first `selection()` call collects the selected text and caches that snapshot for the notification.
- Store the `TextMark` from a selected range to revisit it. Check `matches(path, text)` before painting a saved mark. Replace the selection state when replacing the document.
- For code or diffs, feed `LineSelection::step` the gutter or text gesture and a visible-row mapping. Commit `LineEffect::Ended` on release. Implement `LinePoint::joins` to prevent a drag across unrelated files.

## Virtual rows

Keep logical row and byte positions in `DocumentSelection`. At the start of each paint clear the mounted rows in `SelectionGeometry`, then record each row's measured layout and origin. Pass pointer positions in that same coordinate space. `move_focus_with` can request an offscreen layout from the model while moving the cursor.

Use `virtual_range` to capture just the two keyed endpoints. Before copying, `VirtualDocumentCopyRange::snapshot` checks the list path, revision, keys, child paths and offsets. Use one logical index per selectable text and increment the revision when reordering or replacing content.

The default snapshot collects at most 10,000 rows or 4 MiB of selected UTF-8 including separators. `snapshot_with` accepts a different `SelectionLimit`. Inspect `truncated()` before copying. The static group declines an incomplete copy unless `on_copy` explicitly supplies text. A missing row or invalid exclusion returns `None`.
