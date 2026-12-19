# Parsing and updating a document

```rattle
#![dialect(Rust)]
use rattle_markdown::{Event, Options, Stream, Tag};

fn main() {
    let mut input = Stream::new(Options::commonmark());
    input.push(b"Read [the guide][g].\n\nUnrelated.\n\n");
    assert_eq!(input.stable(), 2);

    let update = input.push(b"[g]: /guide\n\n");
    assert_eq!(update.unchanged, 2);
    assert_eq!(update.amended, vec![0]);

    let doc = input.into_document();
    for event in doc.events() {
        if let Event::Start(Tag::Link { destination, .. }) = event {
            assert_eq!(&**destination, "/guide");
        }
    }
}
```

## Event model

`parse(text)` and `parse_with(text, options)` return an owned `Document`. Each top-level paragraph, quote, list, table, code block, heading, rule, display equation or raw HTML block is a `Block` with a half-open `range` into the source bytes. A range can include a line terminator and leading definitions. Blank separators and stand-alone link definitions can fall outside every range. Retain the original input if you need exact source.

`doc.events()` visits all blocks in order. `doc.blocks()[i].events` is a balanced event sequence in its own right. Push each `Start(tag)` onto a stack and pop at `End(tag.end())`. Consumers should handle adjacent `Text` events.

- Lists carry an optional starting number and a tightness flag. Tight lists keep their paragraph tags. A task marker precedes the item’s first text.
- A code block has one `Text` event containing its body, with line endings normalized to LF. A fence is `closed` only after a matching delimiter. EOF and an enclosing quote or item ending can finish a block while leaving `closed` false. The terminal fence hook only receives explicitly closed fences.
- A table carries one alignment per column. `TableHead` contains cells directly. Each subsequent `TableRow` contains cells, including empty cells added to fill short rows.
- Links and images hold shared `Arc<str>` destinations and titles. Missing references stay literal. The first definition wins, using Unicode case folding and whitespace normalization.
- `Html` is raw, untrusted source. `html::render` escapes tags and suppresses unrecognized URL schemes. `html::render_trusted` passes through HTML and arbitrary destinations. Reserve it for trusted material. GFM tag filtering is only a partial filter.

## Streaming

Use `parse_bytes(bytes)` or `parse_bytes_with(bytes, options)` for a complete buffer. Pass any byte slices to `Stream::push` for incremental updates. The decoder ignores one leading UTF-8 byte-order mark, retains a split UTF-8 scalar or CRLF pair and replaces invalid UTF-8 subparts and NUL with U+FFFD. Original byte positions remain valid. Call `finish()` to flush the final line and reconcile every remaining block. Repeated calls and pushes after EOF do nothing. `into_document()` finishes and returns ownership.

For a cached projection of `stream.document().blocks()`, apply each returned `Update` in this order.

1. Refresh the old block indices in `amended`. A reference definition can change markup in any earlier block.
2. Keep the other blocks before `unchanged`. Replace the old suffix with the current document’s blocks from `unchanged` onward. A suffix can shrink.
3. Optionally reuse `retained_events` at the start of that first changed block. An `append` hint identifies a growing `Text` event and the byte offset where the new suffix starts. A closing code fence can also flip `closed`. Reconsider the final grapheme and wrap, even on an append.

`stable` counts structurally closed blocks. Only explicit amendments can change such blocks. Later blocks are previews. A partial line can become a heading, table, new list item or closing fence on the next push. Potential closing markers stay hidden until disambiguated or EOF.

## How much gets reparsed

The same line parser drives complete and streaming input. It tracks quote and list frames, the current leaf and normalized reference definitions. Previewing a growing container borrows its event allocation and temporarily appends balanced endings. Completing a definition uses an index of unresolved labels to revisit the affected inline sources.

Long top-level paragraphs reuse balanced inline prefixes. The parser looks for a checkpoint once the live suffix reaches 384 bytes. If a single construct offers no boundary for four windows, its current rendering can remain provisional until the block closes. A delimiter spanning a checkpoint may therefore take effect at closure. Closing the block always resolves its full inline source. Open fences append directly to the code buffer, including an unfinished line. The renderer retains usable rows, list items and table measurements. Column changes, reflow and changes to list spacing can require rebuilding a block.

`work()` reports input bytes, logical lines, inline bytes examined, bytes reparsed for references, preview bytes and bytes handled by direct extension. These counters overlap. They measure parser activity, independent of terminal width. A retained document grows with the supplied input, and `Renderer` additionally retains its rows. Unresolved source fragments are released at EOF. This is an append-only API. For arbitrary edits to old input, parse a new document.

## Dialects and limits

`Options::commonmark()` disables extensions. `Options::gfm()` enables tables, tasks, double-tilde strikethrough, extended autolinks and HTML tag filtering. `Options::default()` also recognizes emoji shortcodes and TeX. Set `single_tilde` alongside `strikethrough` for cmark-gfm’s alternate strike syntax. Footnotes and GitHub-specific issue or username expansion are outside the implemented dialects.

Math events keep the original delimiters, including `\(…\)`, `\[…\]`, `$…$`, `$$…$$` and environments such as `align` and `matrix`. An open stream can emit `MathPreview` before the closing delimiter arrives. The terminal [typesets equations](terminal.md#mathematics) and can hand labeled code fences to custom renderers. Neither parser nor renderer executes TeX commands or fetches linked resources. Emoji shortcodes are left alone in code and link destinations.

Reference labels are limited to 999 characters. Bare link destinations support 32 nested pairs of parentheses. A table can synthesize up to 65,536 missing cells before ending. These bounds limit expansion of malformed input. A complete HTML serialization can still be large when many references share a long destination.
