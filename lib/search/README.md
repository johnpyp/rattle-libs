# rattle_search

Find a retry in a log stream and keep the preceding line for context.
Two hits on one line produce a single matching record. The second hit
starts at byte 14 in the original stream.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Options, SearchError, search_reader};

fn main() -> Result<(), SearchError> {
    let log = &b"opening\nretry retry\ndone\n"[..];
    let options = Options { before: 1, ..Options::default() };
    let stats = search_reader(&Literal(b"retry"), log, &options, |record| {
        if record.matched() {
            assert_eq!(record.line_number, 2);
            assert_eq!(record.offset + record.matches[1].start as u64, 14);
        } else {
            assert_eq!(record.bytes, b"opening\n");
        }
        Ok(true)
    })?;
    assert_eq!((stats.matched_lines, stats.matches), (1, 2));
    Ok(())
}
```

Add `//lib/search:rattle_search` and `@rattle//library/std` to your target.
Records borrow the input or the current read buffer and include the final
delimiter when present. Match ranges are relative to `record.bytes`. Return
`Ok(false)` to stop before another read.

## Stop at the first warning in each file

Build the searcher once. Each call starts a fresh set of counts and keeps
its buffers for the next file. The UTF-8 sink receives selected records with
one-based line numbers.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, SearcherBuilder, sinks};

fn main() {
    let mut search = SearcherBuilder::new().max_matches(Some(1)).build();
    let mut first = sinks::UTF8(|number: u64, text: &str| {
        println!("{number} {}", text.trim_end());
        Ok(true)
    });
    for file in [b"start\nWARN\nWARN\n".as_slice(), b"ok\nWARN again\n"] {
        search.search_slice(&Literal(b"WARN"), file, &mut first).unwrap();
    }
}
```

This prints `2 WARN` and `2 WARN again`. Call `search.release_buffers()`
after an unusually large input to give back its reserved storage.

## Search a NUL-separated file list

File names can contain line breaks and invalid UTF-8. Pick a byte
terminator and a byte sink so each name stays intact. Stop after the
first selected path, even if the reader has more data.

```rattle
#![dialect(Rust)]
use rattle_search::{LineTerminator, Literal, SearcherBuilder, sinks};

fn main() {
    let mut scan = SearcherBuilder::new()
        .line_terminator(LineTerminator::byte(0))
        .heap_limit(Some(64 * 1024))
        .build();
    let files = b"notes.txt\0src/\xff\nlib.rt\0main.rt\0";
    let mut first = sinks::Bytes(|number, name: &[u8]| {
        assert_eq!(number, 2);
        assert_eq!(name, b"src/\xff\nlib.rt\0");
        Ok(false)
    });
    let stats = scan.search_reader(&Literal(b".rt"), &files[..], &mut first).unwrap();
    assert!(stats.stopped);
    assert_eq!(stats.matched_records, 1);
}
```

## Preserve an application error

Use `sinks::Records` when a downstream writer can reject a result.
An intentional stop returns statistics. A failed write preserves the
sink's error type, so callers can decide whether to retry.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Record, SearchError, Searcher, sinks::Records};

#[derive(Debug)]
enum ExportError { Full }

fn main() {
    let mut output = Vec::new();
    let mut sink = Records(|row: Record<'_>| {
        if output.len() == 1 {
            return Err(ExportError::Full)
        }
        output.push(row.offset);
        Ok(true)
    });
    let result = Searcher::new().search_slice(&Literal(b"ok"), b"ok\nok\n", &mut sink);
    assert!(matches!(result, Err(SearchError::Sink(ExportError::Full))));
    assert_eq!(output, [0]);
}
```

The free functions `search_reader` and `search_slice` use `SearchError<String>`.
The corresponding `Searcher` methods preserve your [sink's error type](src/sink.rt).
Match on `Config`, `Io`, `Matcher` or `Sink` to handle each source separately.
The [guide](guide.md) covers custom matchers, group replacement and stream limits.

| For | Add |
| --- | --- |
| Linear regex and captures | [rattle_search_regex](regex/README.md) |
| Bounded lookaround and backreferences | [rattle_search_regex::bounded](regex/README.md#match-repeated-text-and-lookaround) |
| Transcoding, byte-order marks and optional memory maps | [rattle_search_io](io/README.md) |
| Terminal, summary and JSON output | [rattle_printer](../printer/README.md) |

The [project search example](io/README.md#search-a-project-tree) combines
the native regex, file decoder and JSON printer. Run
`bazelisk test //lib/search/...` for the core and adapters.
The [compatibility checks](verification.md) also exercise the complete command.

## Caveats / Unsupported

- This combines the roles of grep-matcher and grep-searcher with Rattle
  signatures. Core searches preserve arbitrary bytes. Add the
  [I/O adapter](io/README.md) for text decoding and memory mapping.
- Reader buffering can affect early-stop statistics and inverted context
  at a match limit. A cross-record search buffers the reader through EOF or
  `max_bytes`. Set `heap_limit` to bound retained input and context. Capture
  storage and memory owned by the sink are separate.
- With binary detection enabled, slices and buffered multiline input check
  the first 64 KiB and records sent to the sink. Markers in skipped data
  can go unseen. Only streaming line searches replace `Binary::Convert`
  markers with the record separator.
- `sinks::Bytes`, `sinks::UTF8` and `sinks::Lossy` require line numbers
  and receive selected records only. Use `sinks::Records` for context or
  searches with line numbering disabled.
- Match ranges refer to their record. Captures outside its bounds, such as
  an earlier lookbehind group, have no range in that record.
- These hosted libraries are tested without formal proofs. See the
  [compatibility notes](guide.md#relationship-to-ripgrep-16).
