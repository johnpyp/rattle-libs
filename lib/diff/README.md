# rattle_diff

Compare two UTF-8 texts, export a Git-style patch and read it back.

```rattle
#![dialect(Rust)]

use rattle_diff::{FileDiff, LineRef, Side, parse};

fn main() {
    let change = FileDiff::from_texts("menu.txt", "tea\nmilk\n", "tea\noat milk\n");
    assert_eq!((change.additions(), change.deletions()), (1, 1));
    let files = parse(&change.patch());
    let item = LineRef::new(Side::New, 2);
    assert_eq!(files[0].line_text(item), Some("oat milk"));
    assert_eq!(change.hunks, files[0].hunks);
}
```

Add `//lib/diff:rattle_diff` and `@rattle//library/std` to your Bazel
target's dependencies. The library runs without Git, a terminal or a UI.

## Choose what to keep

- `FileDiff::from_texts` retains both inputs and shows three lines of
  context around changes. Use `from_texts_with` and
  `DiffOptions::new().context(1).ignore_edge_whitespace(true)` to compare
  lines without leading or trailing spaces and tabs. Use `between` for
  different paths, passing `None` for the absent side of a creation or deletion.
- `parse` returns patch-only files. It recognizes Git modes, renames,
  copies, quoted paths, binary markers and missing final newlines.
  `push_patch` appends a file to a multi-file patch buffer.
- `FileDiff`, `Line`, `SplitRow` and the other serializable records implement
  [Serde and Describe](../serde/guide.md). Each entry in `Line.changes`
  carries a half-open `Range<usize>` as `{"start":1,"end":4}` in UTF-8 bytes.
  Clones share complete source texts.
  Use `into_patch_only()` before serialization to omit them and drop the
  ability to expand hidden context. Use `line_text` to look up retained
  lines by side and one-based number.

## Show changes side by side

Run `bazelisk run //lib/diff/examples:review` in the repository.
The example folds a whole-file patch, selects a changed line in split
mode and switches sides to read the previous spelling.

`DiffState` owns the files, visible rows, selection and highlights.
Navigate with `step_line`, `next_hunk` and `prev_hunk`. A view supplies
its own key bindings and renders a slice of `visible_rows()`. File, hunk
and line indices in `DiffLineRef` start at zero. A `LineRef` addresses
a one-based source line instead.

Use `word_diff` for one enclosing highlight per side, or
`word_diff_ranges` for separate edits. In `"limit = 3"` versus
`"tries = 5"`, the latter leaves `" = "` unmarked. Ranges use UTF-8
byte offsets and exclude the end. Call `pair_lines` after editing hunk
lines to refresh partners and highlights.

For arbitrary comparable slices, `myers::diff` returns coalesced
`Equal`, `Delete` and `Insert` runs. The old and new offsets start at zero.

## Caveats / Unsupported

- Parsing is best-effort. ANSI escapes are stripped and truncated hunks
  retain the lines available. The library does not apply patches, preserve
  binary payloads or validate patch paths for filesystem access. Patch
  output uses LF. A change only between LF and CRLF is ignored.
- Use `parse_folded` only for whole-file context. A single hunk beginning
  at the start of both sides is eligible, even if the producer omitted a
  tail. The patch format cannot reveal that omission.
- The linear-space Myers search falls back to a progress split after
  1,024 rounds in each direction. Large changes can have a nonminimal
  edit script. Word highlighting skips lines over 1,000 UTF-16 units.
  The multiple-range API falls back to an enclosing change for long lines
  or over 65,536 unmatched token pairs. Alignment beyond 4,096 candidate
  comparisons uses positional pairing.
- [Rattle contracts](bounds/README.md) cover local partition, fold-window
  and expansion decisions. The parser, shortest-path search and row
  projection have behavioral tests.

Adapted from [Rune's headless diff at 95bb1eb](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-headless/src/diff)
under the [MIT license](LICENSE-MIT).
