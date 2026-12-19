# JSON examples and reference

[Quick start](README.md)

## Build a value

```rattle
#![dialect(Rust)]
use rattle_json::{Number, json};

fn main() -> Result<(), String> {
    let label = "proofs";
    let completed = 3;
    let report = json!({
        "job": label,
        "counts": [completed, completed + 1, -2],
        "progress": {"fraction": Number::try_from(0.75)?, "ready": true},
        "failure": null,
    });
    println!("{}", report.pretty());
    Ok(())
}
```

`json!` builds a `Json` directly. Arrays and objects nest freely. Each expression runs once and the macro borrows its value. Use string literals as keys. In a trusted literal the last occurrence of a key wins, just as in `obj`. The parser rejects duplicate keys in external input.

Literal expressions can contain booleans, characters, text, integers, checked `Number` values and existing `Json`. Options, slices, arrays, vectors and string-keyed maps work when their contents are also infallible. Use `to_value(&record)?` for a typed payload. Use `to_value(&fraction)?` or `Number::try_from(fraction)?` to check a raw float before embedding it.

## Rename fields and send partial updates

A profile API can support older clients while emitting one spelling for each field. For a partial update, omitting a field leaves it unchanged. Sending null clears it.

```rattle
#![dialect(Rust)]
use rattle_json::{Presence, Serde, from_str, json, to_string, to_value};

#[derive(Default, Serde)]
#[serde(deny_unknown_fields)]
struct ProfilePatch {
    #[serde(rename = "displayName", alias = "name")]
    display_name: Presence<String>,
    avatar: Presence<String>,
}

fn main() -> rattle_json::Result<()> {
    let update = from_str::<ProfilePatch>(r#"{"name":"Em"}"#)?;
    assert_eq!(update.avatar, Presence::Missing);
    assert_eq!(to_string(&update)?, r#"{"displayName":"Em"}"#);

    let clear = ProfilePatch { avatar: Presence::Null, ..ProfilePatch::default() };
    let mut profile = json!({"displayName": "Em", "avatar": "avatar.png"});
    profile.merge_patch(&to_value(&clear)?);
    assert_eq!(profile, json!({"displayName": "Em"}));
    Ok(())
}
```

| JSON member | `Presence<String>` | Encoded member |
| --- | --- | --- |
| Absent | `Presence::Missing` (default) | Omitted |
| `"avatar": null` | `Presence::Null` | `"avatar": null` |
| `"avatar": "a.png"` | `Presence::Value("a.png".into())` | `"avatar": "a.png"` |

Omission applies to derived record members. An array element or map entry retains its position or key, so `Presence::Missing` encodes as null there. To omit a map member, leave it out of the map. Use a non-nullable payload type to preserve all three states on a round trip.

Use `rename` and any repeated `alias` entries on a field or enum variant. A renamed field accepts its original spelling only if you include that spelling as an alias. Sending two spellings of one member fails even when the values agree. The compiler rejects duplicate names and aliases within the same type.

The [profile example](examples/src/profiles.rt) covers compatible reads with extra response fields, strict writes and nested enum errors. Derive [`JsonSchema`](../jsonschema/derive/README.md) to describe the canonical names. For legacy inputs, decode and re-encode before checking that schema.

## Tag a variant

```rattle
#![dialect(Rust)]
use rattle_json::{Serde, from_str, json, to_value};

#[derive(Serde)]
pub enum Update {
    Idle,
    Running(u64),
    Failed(String),
}

fn main() -> rattle_json::Result<()> {
    let update = from_str::<Update>(r#"{"Running":3}"#)?;
    let event = json!({"update": to_value(&update)?, "previous": to_value(&Update::Idle)?});
    assert_eq!(event.encode(), r#"{"previous":"Idle","update":{"Running":3}}"#);
    Ok(())
}
```

A unit variant encodes as its name. A variant with one payload encodes as an object with exactly one member. The payload can be any serializable value. Use a named record as the payload when it has several fields. The decoder rejects unknown tags and extra keys in the wrapper.

Named records and enums can be generic. Derive only `Serialize` or `Deserialize` for a one-way conversion. Use a [field adapter](../serde/guide.md#change-a-fields-wire-type) to change one member’s representation.

## Edit a document

```rattle
#![dialect(Rust)]
use rattle_json::{Error, parse, s};

fn main() -> Result<(), Error> {
    let mut doc = parse(r#"{"a/b":[{"~name":"before"}],"obsolete":true}"#)?;
    if let Some(name) = doc.pointer_mut("/a~1b/0/~0name") {
        *name = s("after");
    }
    doc.merge_patch(&parse(r#"{"obsolete":null,"ready":true}"#)?);
    assert_eq!(doc.encode(), r#"{"a/b":[{"~name":"after"}],"ready":true}"#);
    Ok(())
}
```

`pointer` and `pointer_mut` use [JSON Pointer](https://www.rfc-editor.org/rfc/rfc6901#section-4) string syntax. The empty path selects the root. A malformed path, absent key or invalid index returns `None`. [Merge Patch](https://www.rfc-editor.org/rfc/rfc7396#section-2) recursively merges objects and deletes keys whose patch value is null. Arrays, scalar values and a root null replace the target.

`field(key)` distinguishes missing keys from explicit null. For typed access, `doc.field_as::<Optional<String>>("tag")?` returns `Optional(None)` for a missing tag and rejects null. Errors include the member and any nested path, such as `/jobs/2/id`. Calling `field_as` on a non-object always fails.

`get(key)` returns a null reference for a missing field, so lookups can be chained. `as_object()`, `as_array()`, `as_str()`, `as_bool()` and the numeric accessors return `Option` without coercion. The helpers `obj`, `s` and `n` build objects, strings and unsigned numbers.

Use `field_mut(key)` for an existing member whose name may contain `/` or `~`. It takes the literal key and leaves a missing field absent. `put(key, value)` adds or replaces a member. `remove(key)` moves the old value out, returning `Some(Json::Null)` for a null member and `None` for a missing key. Use `as_object_mut()` or `as_array_mut()` to edit the underlying map or vector in place.

## Choose a budget

```rattle
#![dialect(Rust)]
use rattle_json::{Error, Limits};

fn main() -> Result<(), Error> {
    let limits = Limits { max_bytes: 8192, max_depth: 16, max_values: 256 };
    let request = limits.read(&b"[1, 2, 3]"[..])?;
    assert_eq!(limits.encode(&request)?, "[1,2,3]");
    Ok(())
}
```

`Limits::default()` allows 32 MiB of UTF-8, 64 nested containers and 262,144 values. The root counts as one value. A scalar takes zero levels. An object key does not count as another value. The parser caps the depth at 128 even if a caller requests more.

| Input | API | Error |
| --- | --- | --- |
| UTF-8 text | `parse(text)`, `text.parse::<Json>()` or `limits.parse(text)` | `Error` |
| Raw bytes | `limits.parse_bytes(bytes)` | `Error` |
| One document through EOF | `limits.read(reader)` | `Error` |
| Input to be nested in another document | `parse_input(text)` with 48 levels and 65,536 values | `Error` |

`limits.encode(&value)` enforces the same budget while producing compact output. Use it to ensure that a stored record can be read back without parsing the generated text a second time.

`limits.read` buffers one document through EOF and consumes at most one byte beyond the limit. For a persistent connection, give it a reader bounded to the message. `Error` carries an `ErrorKind`, a zero-based byte offset, a one-based line and a one-based Unicode scalar column.

Inside a function returning `rattle_json::Result<T>`, `parse(text)?` and `parse_input(text)?` propagate failures as `DocumentError::Json` with the original location. Use `error.to_string()` when a caller needs a human-readable message.

## Read and write a typed document

```rattle
#![dialect(Rust)]
use rattle_json::{Limits, Serde};

#[derive(Serde)]
struct Swatch {
    name: String,
    rgb: [u8; 3],
}

fn main() -> rattle_json::Result<()> {
    let limits = Limits { max_bytes: 256, ..Limits::default() };
    let input = r#"{"name":"ink","rgb":[10,20,30]}"#;
    let mut swatch = limits.from_reader::<Swatch>(input.as_bytes())?;
    swatch.rgb[2] = 40;
    let mut output = Vec::new();
    limits.to_writer(&mut output, &swatch)?;
    assert_eq!(limits.from_slice::<Swatch>(&output)?.rgb, [10, 20, 40]);
    Ok(())
}
```

Use `limits.from_str::<T>(text)` for a string, `from_slice` for a byte slice and `from_reader` for a reader through EOF. Each parses the complete document before decoding. A fixed array `[T; N]` requires exactly `N` elements. In this example `rgb` requires three integers from 0 through 255.

`to_writer` emits fields directly into a bounded text buffer, then sends the complete encoding to the sink. It adds no trailing newline. The caller controls flushing. `to_vec`, `to_string` and `to_string_pretty` apply the same limits. A custom serializer controls its own allocations.

The text and byte APIs return `rattle_json::Result<T>`. Conversions between a `Json` tree and typed values (`to_value`, `from_value` and `field_as`) return `rattle_serde::Result<T>`. Use `?` to propagate either kind of error from a function returning `rattle_json::Result<T>`.

| Error | Meaning |
| --- | --- |
| `DocumentError::Json(error)` | Parsing, reading or a budget check failed. Inspect `error.kind` and its source position. |
| `DocumentError::Data(error)` | A value does not fit the requested representation. Use `error.pointer()` to locate the member or element. Paths can include keys supplied by the input. |
| `DocumentError::Write(kind)` | The sink failed and may have received a prefix of the document. |

## Stream NDJSON

For a long-lived [NDJSON](https://github.com/ndjson/ndjson-spec#33-parsing) feed, wrap a `BufRead` in `ndjson::Reader` and a `Write` in `ndjson::Writer`. Each record has its own budget. This example keeps processing after a malformed line.

```rattle
#![dialect(Rust)]
use rattle_json::{Limits, Serde, ndjson};

#[derive(Serde)]
struct Count {
    count: u64,
}

fn main() -> Result<(), ndjson::Error> {
    let limits = Limits { max_bytes: 256, ..Limits::default() };
    let bytes = &b"4\r\nbad\n6"[..];
    let mut input = ndjson::Reader::with_limits(bytes, limits);
    let mut out = ndjson::Writer::with_limits(Vec::new(), limits);
    for record in input.records::<u64>() {
        match record {
            Ok(count) => out.write(&Count { count })?,
            Err(error) if error.is_recoverable() => eprintln!("Skipping line {}", error.line()),
            Err(error) => return Err(error),
        }
    }
    out.flush()?;
    assert_eq!(out.into_inner(), b"{\"count\":4}\n{\"count\":6}\n");
    Ok(())
}
```

- Use `Reader::new(input)` and `Writer::new(output)` for default limits. `read()` and ordinary iteration return dynamic `Json` values. Use `decode::<T>()` to read one typed record or `records::<T>()` to iterate. The iterator borrows the reader, so you can switch types or recover the underlying stream afterward.
- `write(&record)` accepts any serializable value. `ndjson::Error::Data { line, source }` includes the physical line and a Serde error with the field path. See the [queue example](examples/src/main.rt) for typed jobs and events.
- LF and CRLF end records immediately. A final value can end at EOF. Delimiters are excluded from the byte limit. Blank lines, bare carriage returns, invalid UTF-8 and malformed records produce errors with one-based physical line numbers. Byte offsets refer to the current line.
- An oversized line is drained through LF or EOF without retaining its tail. The reader buffers at most `max_bytes + 2` input bytes per line. Set a transport timeout if a peer could stall before the delimiter.
- A writer checks limits before sending any bytes, then writes compact JSON and LF. A rejected value leaves the output line available. Call `flush()` to flush a buffered sink before `into_inner()`.
- I/O errors are terminal. The reader reports the failure once and ends. The writer refuses further writes or flushes because a prefix may already have reached the sink.

## Exact numbers and output

The parser follows the [RFC 8259 grammar](https://www.rfc-editor.org/rfc/rfc8259#section-2) with a strict Unicode and object policy. It rejects invalid UTF-8, isolated UTF-16 surrogates, a leading byte-order mark and duplicate keys after unescaping. For example, `"a"` and `"\u0061"` name the same key.

`"1.2300e+2".parse::<Number>()` validates a number without rounding. Encoding retains that spelling, including a signed zero or an exponent outside machine range. Equality of numbers compares spelling. Both `Number::as_f64()` and `Json::as_f64()` opt into rounding and return `None` on overflow to infinity.

Use `Number::try_from(value)?` to convert an `f32` or `f64` before serialization. This rejects NaN and both infinities and preserves the sign of zero. A literal can include the checked `Number`. Typed records can store raw floats directly. The Serde writer rejects non-finite values with the field path.

A `Json` object emits keys in UTF-8 byte order. A derived record emits them in declaration order. Compact encoding is deterministic for the same value. Original whitespace and string escape choices are discarded.

| Output | Compact | Two-space indentation |
| --- | --- | --- |
| Text | `value.encode()` | `value.pretty()` |
| Display | `format!("{value}")` | `format!("{value:#}")` |
| Incremental I/O | `value.write_to(&mut writer)?` | `value.write_pretty_to(&mut writer)?` |

`value.encoded_len()` counts compact bytes without building a string. Stream writers stop on the first I/O error. The caller owns buffering and flushing.

## Run the external corpus

Use the `test_parsing` directory from [JSONTestSuite at revision 1ef36fa](https://github.com/nst/JSONTestSuite/tree/1ef36fa01286573e846ac449e8683f8833c5b26a/test_parsing). The corpus stays outside this repository.

```sh
bazel run //lib/json/corpus:check -- "$JSON_TESTSUITE/test_parsing"
```

Set `JSON_TESTSUITE` to the absolute path of that checkout. The driver checks all 318 fixtures, including two designated valid by the suite that this library rejects for duplicate keys. It checks that every accepted document survives compact and pretty round trips, that byte counts match streaming output, and that the compact form occupies a single line.
