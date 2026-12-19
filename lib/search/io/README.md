# rattle_search_io

Search a UTF-16 stream using a UTF-8 literal. The byte-order mark selects
the decoder. The matching `x` starts at byte 2 in the decoded text `A\nx`.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Options, SearchError};
use rattle_search_io::Input;

fn main() -> Result<(), SearchError> {
    let utf16 = &b"\xff\xfeA\0\n\0x\0"[..];
    let stats = Input::new().search_reader(
        &Literal(b"x"), utf16, &Options::default(), |record| {
            assert_eq!(record.bytes, b"x");
            assert_eq!(record.offset, 2);
            Ok(true)
        },
    )?;
    assert_eq!(stats.matches, 1);
    Ok(())
}
```

Add `//lib/search/io:rattle_search_io`, [`//lib/search:rattle_search`](../README.md)
and `@rattle//library/std` to your target. Set `cc_deps = []` on the hosted
executable for the mapping backend.

`Input::new()` decodes UTF-16 in either byte order with a leading mark and
strips UTF-8 marks. Unmarked data stays byte-for-byte intact.
The initial probe reads at most three bytes. A complete line in that probe
can be returned before the next read. Use `Input::new().raw()` to keep every
byte, including the mark. Match offsets and statistics refer to the decoded
stream.

## Decode a known legacy encoding

Use an explicit decoder for a Windows-1252 export. `max_bytes` counts
source bytes. The six-byte input prefix ending at `é` expands to seven
UTF-8 bytes before matching.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Options, SearchError};
use rattle_search_io::{Encoding, Input};

fn main() -> Result<(), SearchError> {
    let input = Input::new().encoding(Encoding::for_label("windows-1252").unwrap());
    let options = Options { max_bytes: Some(6), ..Options::default() };
    let data = b"A\ncaf\xe9\nsecond\n";
    let stats = input.search_slice(&Literal("café".as_bytes()), data, &options, |row| {
        assert_eq!(row.offset, 2);
        assert_eq!(row.bytes, "café".as_bytes());
        Ok(true)
    })?;
    assert_eq!(stats.bytes_searched, 7);
    assert_eq!(stats.matches, 1);
    Ok(())
}
```

## Reject malformed text before indexing

Automatic mode passes unmarked bytes through unchanged. If a feed promises
UTF-8, select it explicitly, disable byte-order detection and request
strict decoding. A malformed record then has a different outcome from
a valid file with no hits.

```rattle
#![dialect(Rust)]
use rattle_search::{Literal, Options, SearchError};
use rattle_search_io::{Encoding, Input};
use std::io::ErrorKind;

fn main() {
    let utf8 = Input::new().encoding(Encoding::Utf8).bom_sniffing(false).strict(true);
    let pattern = Literal(b"job");
    let scan = |bytes: &[u8]| {
        utf8.search_slice(&pattern, bytes, &Options::default(), |_| Ok(true))
    };
    assert_eq!(scan(b"idle\n").unwrap().matches, 0);
    assert!(matches!(scan(b"\xff\n"), Err(SearchError::Io(e)) if e.kind() == ErrorKind::InvalidData));
}
```

A visitor's own error yields `SearchError::Sink`. For typed sink errors, use
`search_reader_into` or the equivalent method for a slice, file or path.

## Search a project tree

Combine [directory rules](../../ignore/README.md), a
[native regular expression](../regex/README.md) and the
[JSON printer](../../printer/README.md). Add `//lib/ignore:rattle_ignore`,
`//lib/search/regex:rattle_search_regex` and `//lib/printer:rattle_printer`
to the dependencies above.

This scan reads Markdown and text files below the current directory. It
honors `.indexignore`, detects UTF-16 files with a byte-order mark and
writes newline-delimited JSON to standard output. The searcher reuses its
buffers across files. Each sink carries the current path.

```rattle
#![dialect(Rust)]
use rattle_ignore::{WalkBuilder, types::TypesBuilder};
use rattle_printer::JSONBuilder;
use rattle_search::SearcherBuilder;
use rattle_search_io::Input;
use rattle_search_regex::RegexMatcher;
use std::{error::Error, io};

fn main() -> Result<(), Box<dyn Error>> {
    let mut types = TypesBuilder::new();
    types.add("notes", "*.{md,txt}")?.select("notes");
    let mut tree = WalkBuilder::new(".");
    tree.types(types.build()?).add_custom_ignore_filename(".indexignore");

    let todo = RegexMatcher::new_line_matcher(r"\bTODO\b")?;
    let input = Input::new();
    let mut search = SearcherBuilder::new().heap_limit(Some(1024 * 1024)).build();
    let mut output = JSONBuilder::new().build(io::stdout());
    for item in tree.build() {
        let file = item?;
        if let Some(issue) = file.error() {
            eprintln!("{issue}");
        }
        if file.is_file() {
            let mut sink = output.sink_with_path(&todo, file.path());
            input.search_path_into(&mut search, &todo, file.path(), &mut sink)?;
        }
    }
    Ok(())
}
```

For example, `TODO film` on line two of `docs/plan.md` produces a `match`
event with that path and line number. A UTF-16 file containing `TODO orbit`
produces the same event shape with decoded text. `TODOS` fails the word
boundary check.

## Optional memory mapping

Enable mapping with `unsafe { input.memory_map(true) }` only if every
mapped file stays unchanged and untruncated throughout each search,
including while a callback runs. Ineligible files and failed mappings use
streaming I/O. See [Input](src/lib.rt) and [the I/O tests](src/tests.rt).

## Caveats / Unsupported

- Automatic detection recognizes UTF-8 and UTF-16 byte-order marks only.
  Even in strict mode it preserves arbitrary unmarked bytes and bytes after
  a UTF-8 mark. To require UTF-8 regardless of the mark, use
  `encoding(Encoding::Utf8).bom_sniffing(false).strict(true)`.
  For UTF-32, select an explicit [encoding](../../text/README.md).
- Offsets refer to decoded bytes. There is no index mapping them back to
  positions in the original file.
- The optional [mapping backend](../../mmap/README.md) targets x86-64 Linux.
  Mapping a file leaves its cursor unchanged. Streaming can read ahead.
- A search callback can stop a live stream before EOF, except where true
  multiline matching requires buffering the whole input.
