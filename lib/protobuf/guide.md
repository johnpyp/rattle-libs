# Field and compatibility guide

The root of a typed message is a named record. Derive `Serde` and `Describe`, or select `Serialize` or `Deserialize` alongside `Describe` for one-directional use. The encoder writes typed scalar and collection callbacks directly to the wire. The decoder borrows strings and byte slices internally, keeps numeric values in native widths and applies the record's deserializer after merging fields.

## Field mappings

| Rattle field | Default Protobuf declaration | Alternatives |
| --- | --- | --- |
| `i8`, `i16`, `i32` | `int32` | `protobuf:sint32`, `protobuf:sfixed32` |
| `i64` | `int64` | `protobuf:sint64`, `protobuf:sfixed64` |
| `u8`, `u16`, `u32` | `uint32` | `protobuf:fixed32` |
| `u64` | `uint64` | `protobuf:fixed64` |
| `f32`, `f64`, `bool`, `String` | `float`, `double`, `bool`, `string` | Strings require UTF-8 |
| `rattle_serde::Bytes` | `bytes` | `Vec<u8>` is a repeated unsigned integer |
| A record, including a boxed record | Embedded message | `Option<T>` tracks absence |
| `Vec<T>`, `[T; N]` | `repeated` | Fixed arrays check the element count on read |
| `BTreeMap<String, T>` | `map<string, T>` | Use `protobuf:key=int32`, `protobuf:key=bool` or another allowed integral key type |

Choose a fixed-width application type for portable schema IDs and numeric fields. Narrow integer destinations check their range. The [station example](examples/src/main.rt) imports `rattle_datetime_serde::{AsZonedDateTime, native}` and declares `#[serde(id = 2, with = native::required, wire_type = String)]` for a `ZonedDateTime`. This writes an offset date and time as text. Use the [default text form](../datetime/README.md#one-record-across-formats) to retain a named time zone.

Use `#[serde(id = 1, hint = "protobuf:sint32", hint = "protobuf:unpacked")]` to send each signed element separately with ZigZag encoding. Numeric, boolean and enum sequences use packing by default. The decoder accepts packed and unpacked segments in any combination and concatenates them in wire order. If encoding a map, the scalar hint selects its value type. Typed numeric keys use canonical decimal strings in Rattle. Boolean keys use `"true"` or `"false"`. The last entry for a duplicate key wins.

## Presence, enums and alternatives

- Ordinary scalar fields omit the proto3 default on write. An omitted field decodes to zero, false, an empty string or empty bytes. Collections default to empty. A nonoptional embedded record receives its own defaults when absent.
- `Option<T>` and `Presence<T>` distinguish a missing scalar from an explicit default. `Presence::Null` returns an error. Wrap an optional collection in its own message to give it presence.
- A unit enum uses `#[serde(id = 0)]` on its default variant and distinct nonnegative `i32` IDs on the others. To forward unfamiliar enum numbers, include the unnumbered catch-all `#[serde(hint = "protobuf:unknown")] Other(i32)`. A closed enum reports `ErrorKind::UnknownEnum` instead.
- A flattened `oneof` uses an unnumbered optional payload enum. Its alternatives carry unique field IDs in the enclosing message. The most recent alternative wins. Multiple occurrences of the same embedded message merge their fields.

```rattle
#![dialect(Rust)]

use rattle_protobuf::{Codec, Result};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe, Debug, PartialEq)]
enum Action {
    #[serde(id = 2)]
    Label(String),
    #[serde(id = 3, hint = "protobuf:sint64")]
    Adjustment(i64),
}

#[derive(Serde, Describe, Debug, PartialEq)]
struct Change {
    #[serde(id = 1)]
    product: u64,
    #[serde(hint = "protobuf:oneof")]
    action: Option<Action>,
}

fn main() -> Result<()> {
    let codec = Codec::<Change>::new()?;
    let change = Change { product: 7, action: Some(Action::Adjustment(-2)) };
    let bytes = codec.encode(&change)?;
    assert_eq!(bytes, [8, 7, 24, 3]);
    assert_eq!(codec.decode(&bytes)?, change);

    let absent = codec.decode(&[8, 7])?;
    assert_eq!(absent.action, None);
    let explicit = codec.decode(&[8, 7, 24, 0])?;
    assert_eq!(explicit.action, Some(Action::Adjustment(0)));

    let both = codec.decode(&[8, 7, 24, 3, 18, 1, b'X'])?;
    assert_eq!(both.action, Some(Action::Label("X".into())));
    Ok(())
}
```

The key byte `24` selects field 3 as a varint. ZigZag encodes −2 as 3. A zero adjustment still selects that alternative. In the final message, the label comes last and replaces the previous adjustment.

## Forwarding and evolution

`decode` skips unrecognized field numbers and incompatible wire types. `#[serde(deny_unknown_fields)]` makes either an error. Duplicate singular scalar fields use the last value. Embedded messages merge across occurrences before checking any required fields.

For a relay, call `decode_preserving`, edit the resulting `record.value`, and call `encode_preserving`. Inspect `record.unknown().records()` for the original local bytes or `count()` for a recursive total. Unknown bytes follow known fields in their original message. Nested unknowns track map keys and repeated positions. If you reorder or replace repeated children, call `record.discard_unknown()` to avoid transferring metadata to the wrong child. For byte-exact forwarding of the entire input, keep its original bytes. [Protobuf serialization has no universal canonical order](https://protobuf.dev/programming-guides/serialization-not-canonical/).

## Schema export and limits

`proto_file` emits a standalone proto3 file. It converts field names to snake case, appends `_pb` to reserved words, and carries the original external spelling in `json_name` where needed. Enum symbols include their type name to avoid package-level collisions. Invalid names, collisions and incompatible hints return a schema error. Export describes the binary layout. Other languages still need to enforce narrow ranges and fixed array lengths. The source contains only current declarations. Maintain your released schema's reserved tags and names separately.

Use `Codec::<T>::with_limits(Limits { max_bytes: 65_536, ..Limits::default() })?` for a smaller input and output budget. Defaults are 16 MiB per message, depth 64, 262,144 fields including packed elements, and 524,288 values including synthesized defaults. Depth is capped at 128. The outer frame prefix is excluded. Errors expose a kind, message, available byte offset and field number, and an [RFC 6901](https://www.rfc-editor.org/rfc/rfc6901) path such as `/stations/2/readings/4`.

The codec targets proto3 records. Use `protobuf:required` for explicit required-field checking when reading an older binary contract. Proto3 export rejects that hint. The raw reader and writer can carry legacy groups. This package does not parse arbitrary schema files, run RPC services or implement proto2 extension registries, custom defaults, or full ProtoJSON mapping.

## Raw wire access

`wire::Reader` yields borrowed fields in input order and stops after the first error. Each field reports the key offset and payload offset. A length-delimited field may represent a string, bytes, a packed sequence or an embedded message. Use the schema to interpret it. `wire::Writer::write` emits canonical keys, lengths and scalar varints. `append_raw` checks complete field boundaries and retains the original bytes.
