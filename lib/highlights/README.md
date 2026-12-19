# rattle_highlights

Highlight a snippet or an editable document. The public API uses UTF-8
byte ranges and Zed capture names. A range can include trailing whitespace.
Themes can look up `keyword.control` and fall back to `keyword`.

```rattle
#![dialect(Rust)]

use rattle_highlights::{Highlighter, Lang};

fn main() {
    let code = "fn greet() {}";
    let mut lexer = Highlighter::new();
    let lang = Lang::from_name("rs").unwrap();
    let runs = lexer.try_highlight(lang, code).unwrap();
    let (first, token) = &runs[0];
    assert_eq!(code[first.clone()].trim_end(), "fn");
    assert_eq!(token.name(), "keyword.declaration");
}
```

Add `//lib/highlights:rattle_highlights` and `@rattle//library/std` to a
Bazel target. Python translates the pinned module at build time. The
application runs native Rattle without a Wasm engine or an external process.

Use `Lang::from_name` to look up a name or alias, ignoring ASCII case.
For Markdown fences, `Lang::from_name_or_auto` trims whitespace, respects
plain-output tags and uses a generic code scanner for unknown languages.
`Lang::all()`, `Lang::aliases()` and `Token::all()` expose the catalog.

Reuse a `Highlighter` and an output vector with `try_highlight_into`.
Failures clear the vector. The convenience methods `highlight` and
`highlight_into` draw plain text on error. Call `shrink_idle` to release
the lexer buffer. Buffers over 2 MiB are released automatically.

## Edit a document

Run `bazelisk run //lib/highlights/examples:editor` from the repository.
The example replaces an emoji using UTF-16 columns, appends a line at
a UTF-8 byte offset and draws just the visible lines.

1. Open one `HighlightSession::new(lang, text)` per document or diff side.
   `step(0..40, StepBudget::DEFAULT)` advances toward the first 40 lines.
   Once they settle, the next step works ahead. Use `step_until` with a
   cancellation callback to stop between slices. Another step resumes
   pending work. `flush_through` and `flush` finish a prefix or the whole file.
2. Draw with `line_tokens_into` and `line_text`. Line ranges exclude
   terminators and start at zero within the line. `Pending` lines can retain
   previously settled colors. `Plain` lines have no runs. Use
   `doc_tokens_in_lines` for settled runs at whole-document offsets.
3. Use `apply_byte_edit` for a document byte range. For a batch, pass
   `SessionEdit::from_line_bytes` or `SessionEdit::from_utf16` values to
   `apply_edits`. Positions refer to the original document. Overlaps,
   invalid Unicode boundaries and split surrogate pairs leave it unchanged.
   `EditReport` identifies the changed line ranges and revision.
4. Cache settled runs by session stamp and rendering configuration.
   `memory_bytes` reports retained heap capacity. `freeze_if_ready` can
   replace a live lexer with a smaller read-only token table. The next
   real edit recreates the live state. `evict` drops the document until
   `reset` supplies its text again.

## Caveats / Unsupported

- 186 of the 190 bundled lexers are enabled. As in Rune, AsciiDoc, Imba,
  Marko and reStructuredText can stall on specific inputs. Their direct
  lookups return `None`, and their fence tags draw plain text. There are
  no custom JavaScript lexers or browser worker APIs.
- Source and batch replacement text are each limited to 16 MiB. Sessions
  allow 262,144 lines and 65,536 edits per batch. The line bound is
  checked before joining CRLF pairs at edit seams. The default display
  cutoff is 20 KiB per line. Longer lines are scanned for multiline state.
- Each tokenizer has at most 128 MiB of linear memory and 96 nested calls.
  A finite work budget covers calls, loop iterations and bulk operations.
  The limits exclude caller-owned results and document indexes. Use
  `try_highlight` for errors. A faulted session needs `reset`.
- A byte budget is a scheduling hint. A scanner can finish a token or
  examine lookahead before yielding. Cancellation is cooperative. Session
  scanning normalizes line endings internally and retains the original
  bytes. Unusual multiline constructs in Perl, Dockerfile and MDX can
  differ from a single pass.

## Verification and provenance

Run `bazelisk test //lib/highlights/...` for the native suite and editor
example. To compare against a local [Rune checkout at 95bb1eb](https://github.com/anomalyco/rune/tree/95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415/crates/rune-highlights),
run `python3 -B lib/highlights/tests/upstream.py /path/to/rune` from
this repository. The script verifies the upstream sources, builds a
temporary Bazel test and compares 14,100 scans, 4,700 live tokenizations
and 4,700 edits. It separately times a 1,000-line Rust sample. The
reference compiler is needed only for that comparison.

The runtime, fallback scanner and sessions adapt Rune's MIT-licensed
implementation. See `LICENSE-MIT`. The language and token tables and
the unchanged `vendor/highlights.wasm` come from `@pierre/highlights`
0.7.0 under Apache-2.0. See `vendor/LICENSE-APACHE`.
