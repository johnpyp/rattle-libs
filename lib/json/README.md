# rattle_json

Derive `Serde` on a record and read it directly from JSON.

```rattle
#![dialect(Rust)]

use rattle_json::{Serde, from_str, to_string};

#[derive(Serde)]
struct Job {
    #[serde(rename = "name", alias = "title")]
    label: String,
    #[serde(default)]
    attempts: u32,
    owner: Option<String>,
}

fn main() -> rattle_json::Result<()> {
    let mut job: Job = from_str(r#"{"title":"observatory"}"#)?;
    job.attempts += 1;
    assert_eq!(to_string(&job)?, r#"{"name":"observatory","attempts":1}"#);
    Ok(())
}
```

Add `//lib/json:rattle_json` and `@rattle//library/std` to your Bazel dependencies. The library re-exports [Serde](../serde/README.md), including `Serialize`, `Deserialize`, `Optional` and `Presence`. The [formats example](../../examples/formats/src/main.rt) uses the same record for JSON, TOML and YAML.

## Choose an API

| Task | Call |
| --- | --- |
| Read one typed document | `from_str::<Job>(text)?`, `from_slice(bytes)?` or `from_reader(reader)?` |
| Write a record directly | `to_string(&job)?`, `to_string_pretty(&job)?`, `to_vec(&job)?` or `to_writer(writer, &job)?` |
| Customize document limits | Use the same methods on [`Limits`](guide.md#choose-a-budget) |
| Read or edit a dynamic tree | `let mut doc: Json = text.parse()?;`, then `doc.pointer_mut("/jobs/0")` |
| Read one typed member | `doc.field_as::<Job>("current")?` |
| Convert between records and trees | `to_value(&job)?` and `from_value::<Job>(&doc)?` |
| Embed a record in a literal | `json!({"job": to_value(&job)?, "ready": true})` |
| Process one line at a time | [`reader.records::<Job>()` and `writer.write(&job)?`](guide.md#stream-ndjson) |

The reader accepts the alias `title` or the canonical name `name`. Supplying both fails. The writer emits only the canonical name. A missing `attempts` uses its type’s default. Explicit null still fails for `u32`.

An absent `owner` or a JSON null becomes `None`, omitted on output. Add `#[serde(serialize_always)]` to emit `None` as null. Use `Optional<String>` to permit omission and reject null, or `Presence<String>` for [partial updates](guide.md#rename-fields-and-send-partial-updates).

Run `bazelisk run //lib/json/examples:queue` for a [typed NDJSON queue](examples/src/main.rt). Run `bazelisk test //lib/json/...` for the library and example tests. The [streaming benchmark](bench/README.md) measures SSE framing, JSON parsing and typed reads separately and together.

## Continue an import after a bad record

A measurement outside `u16` should fail just its own line. `ndjson::Reader` counts physical lines from one. A type error carries the JSON pointer to the field. Handle I/O errors separately so a truncated transfer never looks like a completed import.

```rattle
#![dialect(Rust)]

use rattle_json::{Deserialize, ndjson::{Error, Reader}};

#[derive(Deserialize)]
struct Reading {
    count: u16,
}

fn main() -> Result<(), Error> {
    let data = b"{\"count\":8}\n{\"count\":-1}\n{\"count\":5}\n";
    let mut reader = Reader::new(data.as_slice());
    let mut total = 0u64;
    let mut rejected = Vec::new();
    for row in reader.records::<Reading>() {
        match row {
            Ok(reading) => total += u64::from(reading.count),
            Err(Error::Data { line, source }) => rejected.push((line, source.pointer())),
            Err(other) => return Err(other),
        }
    }
    assert_eq!(total, 13);
    assert_eq!(rejected, vec![(2, "/count".to_owned())]);
    Ok(())
}
```

This policy stops on malformed JSON. To skip syntax and size errors too, use `error.is_recoverable()` and `error.line()`. A final record can omit its trailing newline. Blank lines count as malformed records.

## Preserve the original member order

```rattle
#![dialect(Rust)]

use rattle_json::{DuplicateKeys, Limits};

fn main() -> rattle_json::Result<()> {
    let source = r#"{"z":1,"a":2,"z":3}"#;
    let view = Limits::default().parse_ordered(source, DuplicateKeys::LastWins)?;
    assert_eq!(view.encode(), r#"{"z":3,"a":2}"#);
    Ok(())
}
```

Parsing as `OrderedJson` via `FromStr` rejects duplicate names. `LastWins` replaces the value in its original position. `KeepAll` retains every occurrence. Iterate `as_object()` for the full list. `field(name)` returns the last occurrence. `into_json` sorts names and rejects unresolved duplicates.

## Caveats / Unsupported

- Strict input requires UTF-8 without a byte-order mark and rejects duplicate keys after unescaping. Derived records ignore unknown keys unless marked `#[serde(deny_unknown_fields)]`.
- Use `#[derive(Serialize)]` for [records that borrow strings or slices](../serde/guide.md#serialize-borrowed-fields). `to_value` builds an owned tree. Typed reads, including `from_value` and `field_as`, cannot borrow from the input. To borrow text from an existing tree, use `doc.field("name").and_then(Json::as_str)`.
- Typed records write fields in declaration order. A `Json` tree sorts object keys. Rewriting discards original whitespace and string escapes. Keep `Number` for exact [number spellings](guide.md#exact-numbers-and-output). Floating-point conversion can round.
- Typed reads load one [bounded document](guide.md#choose-a-budget) before decoding. Nesting has a hard ceiling of 128. `from_reader` reads through EOF. For a live connection use [NDJSON](guide.md#stream-ndjson) or supply a reader bounded to one message.
- `to_writer` buffers and checks the entire document before writing. An I/O failure may leave a prefix in the sink. In-memory operations such as `to_value` and `Json::encode` have no document budget.
- `json!` accepts [infallible expressions](guide.md#build-a-value). Repeated keys in a literal keep the last value. Convert records and raw floats with `to_value(&value)?` before embedding them. NaN and infinities fail conversion.
