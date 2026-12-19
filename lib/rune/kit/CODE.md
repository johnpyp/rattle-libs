# Source and patch review

[Run the review example](examples/code.rt) to see annotations, word changes,
expandable context and both layouts. It renders to a PNG in a headless
runtime. Tests click the controls, type into the editor and read clipboard
effects without accessing the host clipboard.

```sh
bazelisk run //lib/rune/kit:code_demo -- /tmp/review.png
bazelisk run //lib/rune/kit:code_demo -- /tmp/review-split.png dark split
bazelisk test //lib/rune/kit:code_demo_test //lib/rune/kit:rune_kit_test
```

## Show a snippet

```rattle
use rune_kit::{CodeBlock, Kit};
use rune_runtime::El;

fn example(k: &Kit) -> El<()> {
    CodeBlock::new("let temperature = 14;\n")
        .key("weather")
        .language("rattle")
        .title("weather.rt")
        .build(k)
}
```

Use `Diff::new(patch)` for a small unified patch. Both widgets preserve
tabs, line endings and Unicode when copying. The default copy button
emits a runtime effect. `.on_copy_tx(...)` lets the host handle the exact
source. Password fields send no source to a highlighter or copy handler.
For a file editor with folds, line numbers and markers, see the
[editor guide](src/editor/README.md).

For a growing response, keep a `syntax::Highlighter::builtin()` in the
owning view and pass `.highlighter(lexer.clone()).streaming(true)` on
each frame. Clones share the last result and live session. An append
resumes the unsettled suffix. A changed prefix or language starts a new
scan. A custom callback receives the language and source and returns
ordered UTF-8 byte ranges paired with `Syntax` kinds or explicit colours.
Kit drops invalid ranges and ignores overlap with an earlier range.

## Highlight an editable file

```rattle
use rune_kit::syntax::{StepBudget, SyntaxSession, SyntaxTheme};

fn sample() {
    let mut document = SyntaxSession::for_path("src/weather.rt", "let n = 1;\r\n");
    document.apply_byte_edit(8..9, "42").unwrap();
    let step = document.step_until(0..1, StepBudget::new(50, 8192), || false);
    if step.viewport_ready {
        let theme = SyntaxTheme::neutral(false);
        let (_, spans) = document.line_spans(0, &theme, 0).unwrap();
        assert!(!spans.is_empty());
    }
}
```

Syntax line indices and UTF-8 offsets start at zero. Line-relative
highlights exclude the terminator. A batch of `SessionEdit`s refers to
the same pre-edit revision. It can use line byte columns or UTF-16
positions. Invalid boundaries and overlapping ranges reject the batch.

Pass a cancellation predicate to `step_until`. It is checked between
lines or bounded slices. Repeated calls resume work. Use a finite byte
budget on a UI thread, particularly for very long lines. Pending rows
can retain earlier colours below an edit. A ready or plain row has a
settled outgoing lexer state. `flush_through(end)` and `flush()` finish
work synchronously. `SyntaxSessionPool` keeps up to eight sessions and
16 MiB of reported heap by default. A single oversized active session
can remain resident until `evict_over_budget()` or explicit removal.

## Review multiple files

```rattle
use rune_kit::{Kit, diff::{DiffMode, DiffState, DiffView, FileDiff}};
use rune_runtime::El;

fn review() -> DiffState {
    let file = FileDiff::from_texts("src/weather.rt", "let n = 1;\n", "let n = 2;\n");
    let mut state = DiffState::new(vec![file]);
    state.set_mode(DiffMode::Split);
    state
}

fn view(state: &DiffState, k: &Kit) -> El<DiffState> {
    DiffView::new(|s: &DiffState| s, |s: &mut DiffState| s)
        .key("weather-review")
        .focusable(true)
        .scroll_bar(true)
        .build(state, k)
}
```

The host supplies [file data](../../diff/README.md), a stable view key
and a bounded viewport. `PreparedDiff` builds the row index on a worker
before `into_state()` transfers it to the UI. `set_files` refreshes a
review. Use `show_only(Some(index))` to filter without changing file IDs.
`LineRef` identifies a side and a **one-based** file line. Selections,
annotations, comments and the cursor keep these references across layout
changes. Use `.on_visible_rows(...)` to prioritize work on the measured
viewport, excluding overscan.

| Interaction | Result |
| --- | --- |
| File header or folded context | Collapse a file or reveal unchanged lines. Shift opens the full gap. |
| Gutter click, Shift-click or drag | Select complete lines. Click the same single line again to clear it. |
| Text drag, double or triple click | Select glyphs, words or visual lines on the starting side. |
| Horizontal wheel or Shift-wheel | Pan unwrapped code together, keeping numbers and comments fixed. |
| Up, Down, Home, End, Page Up, Page Down | Move the line cursor. Hold Shift to extend. |
| Left or Right | Choose the other side of a paired split row. |
| `j` or `k`, `]` or `[` | Navigate changes or files. |
| Space, Enter, Escape | Toggle a line, request a comment or clear the selection. |
| Ctrl+C or Ctrl+Insert | Copy selected source without gutters or patch signs. |

A parsed patch may omit unchanged text. Register `.on_fetch_text(...)`
to request the matching new-side source. When it arrives, call
`attach_file_text(file, source)`. Use `fail_file_text(file)` to allow a
retry. The callback receives an index into this particular file list.
A host that refreshes files during an asynchronous fetch must discard
stale results. Kit does no path resolution, network access or file I/O.

For editing, call `start_edit(file, line, DiffOptions::default())` on a
source-backed text diff and focus `edit_key()` after mounting the field.
The active line uses a native text input. Cross-line undo and redo use
document patches. The host can read `edit_text()` inside `.on_edit(...)`
and decide what to save. `stop_edit()` accepts the in-memory patch and
`cancel_edit()` restores its baseline. Escape delegates this choice to
the handler when present and otherwise stops editing. Deleted files,
binary data and patch-only reviews stay read-only.

## Caveats / Unsupported

- Synchronous snippets colour a complete-line prefix of at most 128 KiB
  and 32,768 ranges. The full source remains available to copy.
  Editable sessions use the [native lexer limits](../../highlights/README.md).
  Rattle tags select the Rust grammar. Unknown code tags use the generic
  scanner and plain-output tags stay unstyled.
- Diff rows shape at most 4,096 source bytes per cell, clipped at a Unicode
  scalar boundary with an ellipsis. Whole-line copy still reads the full
  row. The built-in diff highlighter includes up to 12 preceding visible
  source lines and 4,096 bytes of context. For exact long-range syntax,
  provide a `DiffHighlightProvider` backed by complete per-side sessions.
  Pending results are retried and settled results use the provider's line
  version. The host requests another frame when fresh colours arrive.
- Virtualization bounds mounted elements. The source and row index remain
  resident. `.whole(true)` builds every row for an outer scroll container.
  Inline changes recompute the file diff synchronously. The 50,000-line
  regression checks mounting, navigation and copy, with no latency claim.
- The port uses Rune's native text layout, focus and scroll machinery.
  Cross-mode transitions replace the list layout immediately. The field
  controls its own horizontal caret visibility while a line is edited.

The interaction model, token mapping and language paths follow
[Rune Kit at 95bb1eb](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-kit-core/src).
See [Rune's MIT notice](../LICENSE).
