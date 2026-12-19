# rattle_toml

Read a configuration into a typed Rattle record, inspect a field in its original source, or edit a dynamic table. Add `//lib/toml:rattle_toml`, `//lib/serde:rattle_serde` and `@rattle//library/std` to your Bazel dependencies.

```rattle
#![dialect(Rust)]

use rattle_serde::Serde;
use rattle_toml::{Result, from_reader, to_writer};

#[derive(Serde)]
#[serde(deny_unknown_fields)]
struct Exposure {
    filter: String,
    #[serde(rename = "duration-ms", alias = "ms")]
    duration: u32,
    observer: Option<String>,
}

fn main() -> Result<()> {
    let mut shot: Exposure = from_reader("filter = 'red'\nms = 1200".as_bytes())?;
    shot.duration *= 2;
    let mut out = Vec::new();
    to_writer(&mut out, &shot)?;
    assert_eq!(out, b"duration-ms = 2400\nfilter = \"red\"\n");
    Ok(())
}
```

The [observatory example](examples/src/main.rt) imports `rattle_datetime_serde::{AsZonedDateTime, native}` from the [optional calendar adapters](../datetime/serde/README.md). It uses `#[serde(with = native::required)]` to keep the start time’s fixed offset in a [Jiff `ZonedDateTime`](../datetime/README.md#one-record-across-formats). It combines multiple `[[exposures]]` and an optional observer. Run it with `bazelisk run //lib/toml/examples:observatory`.

## Choose an API

| Task | Call |
| --- | --- |
| Deserialize a record from text or UTF-8 bytes | `from_str::<Schedule>(text)?` or `from_slice::<Schedule>(bytes)?` |
| Read or write a complete document | `from_reader::<Schedule>(reader)?` or `to_writer(writer, &schedule)?` |
| Inspect or edit dynamic data | `parse(text)?`, then `get("key")`, `as_table_mut()` or `as_array_mut()` |
| Convert records to and from dynamic values | `to_value(&record)?` and `from_value::<Schedule>(&value)?` |
| Locate a value or decode the same input multiple ways | `let doc = parse_spanned(text)?;` then `doc.source("/exposures/0/ms")` or `doc.deserialize::<Schedule>()?` |
| Write a record or table | `to_string(&record)?` or `to_string_pretty(&record)?` for multiline arrays |

`Document::span` takes an [RFC 6901 pointer](https://www.rfc-editor.org/rfc/rfc6901) and returns a half-open byte range. Use `~0` for a tilde and `~1` for a slash inside a key. A header points to its brackets. An implicit parent points to its first key. `doc.into_value()` moves decoded strings and keys into an editable table.

A failed typed conversion carries the actual input path, including any alias. For example, `ms = -1` inside the first exposure gives `error.path == "/exposures/0/ms"`. Use `error.span()` to highlight the offending literal and `error.line` and `error.column` for one-based positions. A missing field points to its closest existing parent. Encoding errors have no source span.

Match `ErrorKind::Read(kind)` or `ErrorKind::Write(kind)` to inspect the original `io::ErrorKind`.

## Change one value while keeping comments

Use a source span when the user will keep editing the file by hand. Here a settings editor updates the second exposure without rewriting either table header or changing the first exposure’s numeric style.

```rattle
#![dialect(Rust)]

use rattle_toml::{Result, parse_spanned};

fn main() -> Result<()> {
    let mut source = String::from(
        "[[exposures]]\nms = 1_200\n[[exposures]]\nms = 500  # preview\n"
    );
    let path = "/exposures/1/ms";
    let doc = parse_spanned(&source)?;
    let old = doc.span(path).unwrap();
    assert_eq!(doc.source(path), Some("500"));
    source.replace_range(old, "750");

    let edited = parse_spanned(&source)?;
    assert_eq!(edited.source(path), Some("750"));
    assert!(source.ends_with("ms = 750  # preview\n"));
    assert!(source.contains("ms = 1_200"));
    Ok(())
}
```

The range belongs to the exact input passed to `parse_spanned`. Reparse after a change before using positions for another edit. A missing key has no value span, so insertion needs a separate placement decision.

## Data and compatibility

- [TOML 1.1](https://toml.io/en/v1.1.0) is the default. For [1.0](https://toml.io/en/v1.0.0), use `Options { version: Version::V1_0, ..Options::default() }` and call the same methods on that value. Both writers emit 1.0-compatible syntax.
- `Table` is a `BTreeMap<String, Value>`. Writers emit ordinary entries before subtables and use double-bracket headers for nonempty arrays of tables. Bytes encode as arrays of integers.
- `Datetime` is the shared `Temporal` enum. It distinguishes offset timestamps, local timestamps, dates and times. The reader normalizes separators to `T` and `Z`, supplies omitted seconds and keeps all fractional digits.
- `Options` limits documents to 16 MiB, depth 64 and 262,144 values by default. The root table is free. Implicit tables, arrays and individual table elements count. The hard depth ceiling is 128. Both writers check the final byte count, including escapes and repeated headers.

## Caveats / Unsupported

- `from_reader` buffers one document through EOF or one byte past `max_bytes`. If the stream carries more data, limit the reader to the document’s byte length.
- `to_writer` renders and validates the entire document in memory before writing. Encoding errors leave the writer untouched. An I/O failure can leave a partial write. The caller controls flushing.
- Rewriting sorts keys and discards comments, whitespace, original quoting and numeric spellings. To preserve the surrounding document, locate an existing literal with `parse_spanned` and replace only its byte range in the original text.
- Documents require a table or record at the root. Wrap standalone scalars and lists in a named field. TOML has no null. Optional absent record fields are omitted, while explicit null and `None` inside a list or map fail to encode.
- Integers must fit a signed 64-bit value. Floats use binary64, including signed zero, infinities and NaN. Very precise decimals can round, and an overflowing finite literal fails. Use a quoted string for exact decimal text or large identifiers.
- The reader preserves `-00:00` and accepts a seconds field of `60` without consulting a historical leap-second table. The [Jiff adapters](../datetime/README.md#one-record-across-formats) require a known offset for an instant, reject leap seconds and accept up to nine fractional digits. Keep `Datetime` for values outside those limits.

## Verification

Run `bazelisk test //lib/toml/...` for record, error, syntax and deterministic generation tests. The generators cover nested tables, mixed arrays, arbitrary float bits, Unicode keys, numeric bases, clocks and malformed input.

To reproduce the conformance check, unpack [toml-lang/toml-test at 96fd088](https://github.com/toml-lang/toml-test/tree/96fd088448ec0f4d9f061c730ed7854399c46faf) and pass its absolute `tests` directory to the development utility.

```sh
bazelisk run //lib/toml/corpus:check -- /path/to/toml-test/tests
```

The utility checks 208 valid and 509 invalid TOML 1.0 cases plus 218 valid and 502 invalid TOML 1.1 cases. For each valid input it compares the decoded types and values with the fixture, writes both styles and checks both results again under 1.0. Only this utility reads JSON fixtures. The library uses Rattle, its standard library, Jiff and Serde.

The API follows the [Rust toml crate](https://docs.rs/toml/latest/toml/) and its typed and dynamic approaches. The parser and writer are independent Rattle implementations. The [upstream test suite](https://github.com/toml-lang/toml-test) stays external under its [MIT license](https://github.com/toml-lang/toml-test/blob/96fd088448ec0f4d9f061c730ed7854399c46faf/LICENSE).
