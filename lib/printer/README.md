# rattle_printer

Render byte searches to any `std::io::Write`. Add `//lib/printer:rattle_printer`,
[`//lib/search:rattle_search`](../search/README.md) and `@rattle//library/std` to your Bazel dependencies.

```rattle
#![dialect(Rust)]
use rattle_printer::StandardBuilder;
use rattle_search::{Literal, SearcherBuilder};

fn main() {
    let find = Literal(b"TODO");
    let mut printer = StandardBuilder::new()
        .column(true)
        .stats(true)
        .build_no_color(Vec::new());
    let mut search = SearcherBuilder::new().before_context(1).build();
    {
        let mut sink = printer.sink_with_path(&find, "notes.txt");
        search.search_slice(&find, b"shopping\n  TODO milk\n", &mut sink).unwrap();
        assert_eq!(sink.stats().unwrap().matches(), 1);
    }
    assert_eq!(printer.into_inner().as_slice(),
        b"notes.txt-1-shopping\nnotes.txt:2:3:  TODO milk\n");
}
```

## Choose an output format

| Builder | What it writes |
| --- | --- |
| [`StandardBuilder`](src/builder.rt) | Matching lines, headings, context, byte offsets, one-based columns, captures and replacements |
| `SummaryBuilder` | Selected line counts, occurrence counts, paths with or without hits, or silent status via `SummaryKind` |
| `JSONBuilder` | Begin, match, context and end events. Non-UTF-8 fields carry base64 `bytes` instead of `text`. |
| `PathPrinterBuilder` | Paths alone with optional escaping, separator conversion and custom terminators |

Use `sink(&find)` for anonymous inputs. Sinks track the last search with
`has_match()`, `match_count()` and `binary_byte_offset()`. With statistics
enabled, `stats()` accumulates across searches through the same sink. JSON
always tracks statistics. Combine `Stats` with `+=` for an overall report.

- Configure [`ColorSpecs`](src/color.rt) and [`HyperlinkConfig`](src/path.rt)
  explicitly for terminal output. `build_no_color` suppresses terminal decorations.
- `replacement` expands `$0`, indexed and named captures, `${name}` and `$$`.
  Offsets refer to bytes. Long-line previews honor [grapheme boundaries](../grapheme/README.md).
- For concurrent workers, share [`Printer::new(Options)`](src/lib.rt).
  Create a `file` with an independent writer per search, feed `visit` until it
  returns false, then call `finish` with the search counts. Use `summary` once
  after merging the results. `try_visit` and `try_finish` preserve typed errors.

## Count hits across files

Choose `CountMatches` when one line may contain several occurrences. Reuse the printer to write one report, and give each input its own sink so paths stay associated with the right count.

```rattle
#![dialect(Rust)]
use rattle_printer::{SummaryBuilder, SummaryKind};
use rattle_search::{Literal, Searcher};

fn main() {
    let pattern = Literal(b"retry");
    let mut search = Searcher::new();
    let mut report = SummaryBuilder::new()
        .kind(SummaryKind::CountMatches)
        .exclude_zero(false)
        .separator_field(b" = ".to_vec())
        .build_no_color(Vec::new());

    for (path, body) in [("api.log", "retry retry\n"), ("db.log", "ready\n")] {
        let mut sink = report.sink_with_path(&pattern, path);
        search.search_slice(&pattern, body.as_bytes(), &mut sink).unwrap();
    }
    assert_eq!(report.into_inner().as_slice(), b"api.log = 2\ndb.log = 0\n");
}
```

Switch to `SummaryKind::Count` for one count per matching line, or `SummaryKind::PathWithMatch` for a file list.

## Read structured results without losing bytes

The default JSON format writes one event per line. Here the line contains invalid UTF-8. Its `bytes` field preserves the complete match line, including the original newline. Add `//lib/json:rattle_json` and `//lib/encoding:rattle_encoding` to read the events back.

```rattle
#![dialect(Rust)]
use rattle_encoding::base64::STANDARD;
use rattle_json::parse;
use rattle_printer::JSONBuilder;
use rattle_search::{Literal, Searcher};

fn main() {
    let input = b"id=\xff\n";
    let pattern = Literal(b"id=");
    let mut printer = JSONBuilder::new().build(Vec::new());
    let mut search = Searcher::new();
    search.search_slice(&pattern, input, &mut printer.sink(&pattern)).unwrap();

    let events = String::from_utf8(printer.into_inner()).unwrap();
    let hit = events.lines()
        .map(|line| parse(line).unwrap())
        .find(|event| event.get("type").as_str() == Some("match"))
        .unwrap();
    let encoded = hit.pointer("/data/lines/bytes").unwrap().as_str().unwrap();
    assert_eq!(STANDARD.decode(encoded).unwrap(), input);
}
```

For a valid UTF-8 line, read `/data/lines/text` directly.

## Caveats / Unsupported

- Paths use Unix APIs. Native Windows builds are unsupported. The caller chooses
  whether to emit ANSI colors and OSC 8 links. Paths that fail canonicalization
  print without a link.
- Columns are one-based byte positions. `max_columns` checks byte length, so
  neither value measures the number of cells a line occupies on screen.
- Keep the searcher's default `collect_matches(true)` for highlighting, columns,
  replacements, JSON submatches and occurrence counts. The printer relies on
  the searcher to supply individual match ranges.
- The printer buffers each rendered record before writing it. With
  `per_match(true)`, a long line can occupy memory once per hit in that record.

See [executable examples](src/tests.rt). Run `bazelisk test //lib/printer:all`.
Adapted from [grep-printer 16.0.0](https://github.com/BurntSushi/ripgrep/tree/16.0.0/crates/printer)
under the [MIT license](LICENSE-MIT).
