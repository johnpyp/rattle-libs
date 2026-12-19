# Writing portable records and formats

[Quick start](README.md)

## Encode a partial update

```rattle
#![dialect(Rust)]

use rattle_serde::{Presence, Serde, Value, from_value, to_value};

#[derive(Serde, PartialEq, Debug)]
struct Patch {
    nickname: Presence<String>,
    location: Option<String>,
}

fn main() -> rattle_serde::Result<()> {
    let patch = Patch { nickname: Presence::Null, location: None };
    let data = to_value(&patch)?;
    let Value::Object(fields) = &data else { panic!() };
    assert_eq!(fields.get("nickname"), Some(&Value::Null));
    assert!(!fields.contains_key("location"));
    assert_eq!(from_value::<Patch>(&data)?, patch);
    Ok(())
}
```

| Record member | Missing on input | Null on input | Omitted on output |
| --- | --- | --- | --- |
| `String`, `bool`, numbers, lists | Error | Error | Never |
| `Option<T>` | `None` | `None` | `None` |
| `Optional<T>` | `Optional(None)` | Decode as `T` | `Optional(None)` |
| `Presence<T>` | `Missing` | `Null` | `Missing` |

Use `Optional<String>` for an omittable string that rejects null. A present value always goes through the inner decoder, so `Optional<Option<String>>` accepts null as `Optional(Some(None))`. Call `as_ref()` or `into_option()` to work with the inner option.

Outside a record, a missing value becomes null. In particular an optional list element keeps its position. Format writers can reject a value they cannot represent. TOML rejects explicit nulls.

At the record boundary, `Presence::from_field(None)` means missing and `Presence::from_field(Some(None))` means null. Use `presence.as_field()` to borrow the same three states. For a [lossless round trip](selection/README.md), the payload must encode as a non-null value. For example, `Presence::Value(None)` writes as null and reads back as `Presence::Null`.

Named records can have generic type parameters. Use `#[serde(rename = "displayName", alias = "name", alias = "label")]` on fields or enum variants. Receiving two spellings for one field fails, even if the values agree. The compiler rejects ambiguous declarations before reading input.

A unit enum variant uses a string. A variant carrying one value uses a single-key object, for example `{"Paid":75}`. Use a record for a multi-field payload. This is the [external tagging convention](https://serde.rs/enum-representations.html). For compatibility with [serde_norway](https://docs.rs/serde_norway/latest/serde_norway/enum.Value.html) payload tags, choose `Emitter::new().tagged_enums(true)` and `Loader::new().tagged_enums(true)` in YAML.

## Retain additional fields

When editing a document from another service, keep new fields in an explicit map. Use one `#[serde(flatten)]` per record that needs to retain them. A record without a collector ignores unexpected keys by default. Put `#[serde(deny_unknown_fields)]` on the record to reject them instead.

```rattle
#![dialect(Rust)]

use rattle_json::{Json, from_value, json, to_value};
use rattle_serde::Serde;
use std::collections::BTreeMap;

#[derive(Serde)]
struct Note<T> {
    #[serde(alias = "text")]
    body: String,
    #[serde(flatten)]
    extra: BTreeMap<String, T>,
}

fn main() -> rattle_serde::Result<()> {
    let input = json!({"text": "draft", "rating": 4, "owner": null});
    let mut note: Note<Json> = from_value(&input)?;
    note.body = "published".into();
    assert_eq!(to_value(&note)?, json!({"body": "published", "rating": 4, "owner": null}));
    Ok(())
}
```

The map starts empty when every key is declared. Both `body` and `text` belong to the named field. Adding either key to `extra` produces a `DuplicateField` error on output, even if the named field would be omitted. The Rattle field name `extra` has no special meaning in the document.

Choose `Json` for arbitrary JSON, `rattle_serde::Value` for native byte strings and temporal values, or a specific value type such as `Option<u8>` to validate every extra member. Null entries stay present when the value type permits them. A failed conversion points at the actual input key. The map retains values, while the format controls ordering, number spelling and comments.

Both `BTreeMap<String, T>` and `HashMap<String, T>` work. A write-only record can borrow the map. `Describe` lists the named fields in `Type::Record.fields` and exposes the map's value descriptor in `additional`. The [JSON Schema derive](../jsonschema/derive/guide.md#which-values-fit) uses it for `additionalProperties`.

## Serialize borrowed fields

Use `Serialize` to publish data you already own. The [roster example](examples/src/main.rt) borrows its event name and attendee list, so building the record needs no copies.

```rattle
#![dialect(Rust)]

use rattle_serde::{Serialize, Value, to_value};

#[derive(Serialize)]
struct GuestList<'a, T> {
    event: &'a str,
    attendees: &'a [T],
}

fn main() -> rattle_serde::Result<()> {
    let title = String::from("Orientation");
    let guests = vec![String::from("Lee"), String::from("Lin")];
    let list = GuestList { event: &title, attendees: &guests };
    let Value::Object(fields) = to_value(&list)? else { panic!() };
    assert_eq!(fields["attendees"], to_value(&guests)?);
    Ok(())
}
```

`Serialize` and `Describe` accept named lifetimes before type parameters on records and enums. A field adapter receives a reference to the field, so a writer for `&str` takes `&&str`. The encoder borrows the input while `to_value` builds an owned tree. Use owned field types such as `String` and `Vec<T>` for deserialization.

## Choose when to use a default

```rattle
#![dialect(Rust)]

use rattle_serde::{Serde, Value, from_value, to_value};

fn retries() -> u8 { 3 }

#[derive(Serde)]
struct Job {
    #[serde(default = retries, alias = "attempts")]
    retries: u8,
    #[serde(default)]
    tags: Vec<String>,
    #[serde(serialize_always)]
    failure: Option<String>,
}

fn main() -> rattle_serde::Result<()> {
    let job: Job = from_value(&Value::Object(Default::default()))?;
    assert_eq!(job.retries, 3);
    assert!(job.tags.is_empty());
    let Value::Object(fields) = to_value(&job)? else { panic!() };
    assert_eq!(fields["failure"], Value::Null);
    Ok(())
}
```

`default` calls the field type’s `Default::default()`. Use `default = path` for a zero-argument function returning the field’s type. Both replace `Deserialize::missing()` for that member. The function runs only if neither the canonical name nor any alias is present. Explicit null and invalid input go through the regular field decoder. Duplicate spellings fail before either function runs.

`serialize_always` bypasses the record’s omission check and calls the field writer even for `None`. A custom writer controls the resulting representation. This setting changes output only. For a round trip, choose a type that accepts the emitted value. For example, `Optional<String>` rejects a null written for `Optional(None)`. These settings apply to record fields only.

## Choose a representation

- `to_value` builds an owned tree. `from_value` borrows that tree and returns typed data. `Value::Number` preserves the exact numeric spelling. Each text writer validates that spelling against its own grammar. Unsigned and signed integer widths extend through 128 bits. Typed floats retain a fractional marker for values like `1.0`. Acceptance of infinities and NaNs depends on the format.
- `Bytes(Vec<u8>)` carries a contiguous byte string. Formats can emit binary data directly or fall back to an array. `Vec<u8>` always describes a list of integers. Fixed arrays check their size before decoding children.
- Both `BTreeMap<String, T>` and `HashMap<String, T>` emit keys in sorted order. `Box`, `Arc` and `Rc` encode by content. Each read creates a new owner. Shared identity and cycles require explicit application IDs.
- `Temporal` distinguishes offset date-time, local date-time, date and time literals without rounding or consulting local time. The [Jiff calendar types](../datetime/README.md#one-record-across-formats) accept matching native literals and normally serialize as text. Import `native` and the named implementation for your type from [`rattle_datetime_serde`](../datetime/serde/README.md) and add `#[serde(with = native::required)]` to write native TOML values and read strict date or time strings in other formats. Use `native::optional` for `Option<T>` or `native::list` for `Vec<T>`.
- `std::ops::Range<T>` is a record with `start` and `end`. A half-open range such as `2..5` becomes `{"start":2,"end":5}`. Endpoints retain their type and order, even for an empty or descending range. Formats that require explicit field IDs need an application record with numbered fields.
- `std::time::Duration` uses `secs: u64` and `nanos: u32`. Nanoseconds must be below one billion.

## Change a field's wire type

```rattle
#![dialect(Rust)]

use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe)]
struct Window {
    #[serde(with = epoch)]
    start: i64,
}

mod epoch {
    use rattle_serde::{Describe, Deserialize, Deserializer, Error, Result, Serializer, Type};

    pub type Schema = String;

    pub fn serialize<S: Serializer>(ticks: &i64, target: S) -> Result<S::Output> {
        target.string(&format!("t{ticks}"))
    }

    pub fn deserialize<D: Deserializer>(source: &D) -> Result<i64> {
        String::deserialize(source)?
            .strip_prefix('t')
            .and_then(|value| value.parse().ok())
            .ok_or_else(|| Error::expected("a tick count beginning with t"))
    }

    pub fn describe() -> Type { Schema::describe() }
}

fn main() -> rattle_serde::Result<()> {
    let data = rattle_serde::to_value(&Window { start: 12 })?;
    let copy: Window = rattle_serde::from_value(&data)?;
    assert_eq!(copy.start, 12);
    Ok(())
}
```

The module path is unquoted. The adapter receives the format's serializer directly. The original field type supplies `skip_field` and `missing` unless the member opts into `serialize_always` or a default, respectively. To customize a single direction, set `serialize_with = path::encode` or `deserialize_with = path::decode`. Set `wire_type = String` to declare an explicit encoded type. `Describe` uses the module's `describe` function, and schema derives can use the module's `Schema` alias.

## Inspect a binary schema

Derive `Describe` separately when a format needs field metadata. Set `#[serde(id = 4)]` on a field or enum variant for a stable logical identifier. IDs are unique within their record or enum. An absent ID stays absent. Each binary adapter checks its own numeric ranges and reservations.

Use a namespaced `hint` for format-specific information, such as `#[serde(id = 4, hint = "protobuf:sint32")]`. Repeat `hint` when needed. Adapters should validate their namespace and ignore others. The generated descriptor keeps hints in a static slice.

`T::describe()` returns a `Type`. A record's `fields` expose each canonical name, aliases, ID, hints and a lazy child type. Call `(fields[i].ty)()` to inspect a child. An enum's `variants` preserve declaration order and report an optional payload type. Traverse children on demand for recursive types. Ordinary encoding and decoding do not construct a type tree.

## Build an adapter

The [Serde data model](https://serde.rs/data-model.html) separates how a user type presents itself from how a format writes it. This implementation follows that design in Rattle. The owned representation draws on [serde_json values](https://docs.rs/serde_json/latest/serde_json/value/enum.Value.html) and [native TOML dates](https://docs.rs/toml/latest/toml/enum.Value.html).

A streaming writer implements [Serializer](src/ser.rt) with `Sequence` and `Map` builders. The writer controls its output type and error handling. Binary writers can override `signed`, `unsigned`, `float`, `bytes`, `record`, `unit_variant`, `newtype_variant` and `Map::field`. Propagate child errors with `e.index(i)` or `e.field(key)`. [The tests](src/tests.rt) include a typed event sink that never allocates an intermediate tree.

A self-describing reader implements [Deserializer](src/de.rt) by returning a borrowed `View` of one node. Typed numeric readers can override `is_null`, `signed`, `unsigned` and `float` to avoid decimal conversion, including inside optional and repeated fields. Input byte, recursion and allocation limits belong to the format reader. Direct `to_value` and `from_value` process trusted in-memory trees.

Inspect `Error::kind` and `error.path()`, or get an escaped [JSON Pointer](https://www.rfc-editor.org/rfc/rfc6901) with `error.pointer()`. `error.nearest(root)` locates the closest existing node for a source diagnostic. Use `nearest_by` if source marks live in a different tree. Diagnostics can include input key names. Keep sensitive map keys out of logs.
