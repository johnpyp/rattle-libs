# FlatBuffers field and compatibility guide

[Quick start](README.md) · [Shared Serde guide](../serde/guide.md) · [FlatBuffers schema reference](https://flatbuffers.dev/schema/)

## Declare a portable table

Derive `Serde` and `Describe` on each record and enum. The root must be a named record. Assign each table field a stable `#[serde(id = N)]` from 1 through 32765. The native slot and the exported `.fbs` ID are `N - 1`. A gap creates a deprecated placeholder in the exported schema, keeping its slots contiguous for `flatc`. A sparse high ID increases the vtable size.

Names and aliases never appear in the binary. `rename` sets the canonical Serde name for error paths and schema export. The exporter replaces hyphens with underscores, prefixes keywords and leading digits with `fb_`, and rejects collisions and nonportable names. The namespace may be empty or dot-separated. Keep distinct exported types uniquely named.

| Rattle declaration | FlatBuffers representation |
| --- | --- |
| `bool`, `i8` to `i64`, `u8` to `u64`, `f32`, `f64` | Matching fixed-width little-endian scalars |
| `String`, `char` | UTF-8 string with a byte count and a trailing zero |
| `Bytes`, `Vec<u8>` | `[ubyte]`. Use `Bytes` for a contiguous binary payload |
| Named record | Table, including recursive records through `Box` |
| `Vec<T>`, `[T; N]` in a table | Vector. The Rattle reader enforces a fixed array's exact count |
| `BTreeMap<String, T>`, `HashMap<String, T>` | Sorted vector of generated entry tables with `key:string (key)` and `value:T` |
| Unit enum | Integer with explicit variant IDs and a default storage width of one byte |
| Enum with one table payload in every variant | FlatBuffers union with a preceding one-byte discriminator |

For portable integer widths, prefer fixed-width types over `usize` and `isize`. Use a field adapter with `#[serde(with = ...)]` or `wire_type` for 128-bit numbers, date-time values, and other application-specific encodings. Wrap nested vectors, optional elements, optional map values and vector elements carrying unions in a table.

## Presence and evolution

Ordinary table scalars default to zero or false and can be omitted when equal to that default. A non-optional string, byte string, vector, map, nested record or union must be present. An empty vector is present. Use `Option<T>` for a field that can be absent, including a new reference field added while older buffers are in circulation. Optional scalars use `= null` in the generated schema. A reader can distinguish `Some(0)` from `None`.

`Presence::Missing` omits the field. `Presence::Null` returns an encoding error because this wire format has no second null state. Changing a scalar default can reinterpret an old buffer. Follow the [FlatBuffers evolution rules](https://flatbuffers.dev/evolution/) when adding, retiring or renaming fields.

Use namespaced `#[serde(hint = "...")]` options on fields. Other formats' hints are ignored.

| Hint | Effect |
| --- | --- |
| `flatbuffers:default=-30` | Non-optional scalar default. Use true or false for bool, a finite number for floats, or the canonical name for enums |
| `flatbuffers:byte`, `short`, `int`, `long` with the same prefix | Select a signed integer width. Values must fit |
| `flatbuffers:ubyte`, `ushort`, `uint`, `ulong` with the same prefix | Select an unsigned integer width. Enums support the first three |
| `flatbuffers:struct` | Embed a record or vector element as a fixed-layout struct |

Struct IDs must be contiguous from 1. Their order defines layout, including padding for alignment. A nested record inside a struct is also inline. Only scalars, unit enums, structs and nonempty fixed arrays of those types are supported. Changing the layout changes the schema. Prefer a table if the shape may evolve.

Unit enum IDs are their wire values, including 0. Provide a variant with ID 0 or an explicit default for a non-optional scalar enum. A closed enum rejects unknown values. An unnumbered `#[serde(hint = "flatbuffers:unknown")] Other(u32)` variant can preserve them. Keep the storage hint consistent across every use of an exported enum.

A union occupies two consecutive slots. Set the field ID to the second slot's one-based number and leave the preceding ID free. Give each alternative a unique ID in 1 through 255. Tag zero is reserved for absence.

```rattle
#![dialect(Rust)]

use rattle_flatbuffers::{Codec, Result};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe, Debug, PartialEq)]
struct Sensor {
    #[serde(id = 1)] value: i32,
}

#[derive(Serde, Describe, Debug, PartialEq)]
struct Note {
    #[serde(id = 1)] text: String,
}

#[derive(Serde, Describe, Debug, PartialEq)]
enum Event {
    #[serde(id = 1)] Reading(Sensor),
    #[serde(id = 4)] Message(Note),
}

#[derive(Serde, Describe, Debug, PartialEq)]
struct Envelope {
    #[serde(id = 1)] serial: u64,
    // ID 2 carries the discriminator.
    #[serde(id = 3)] event: Option<Event>,
}

fn main() -> Result<()> {
    let codec = Codec::<Envelope>::new()?;
    let message = Envelope {
        serial: 27,
        event: Some(Event::Message(Note { text: "Offline".into() })),
    };
    let bytes = codec.encode(&message)?;
    let table = codec.verify(&bytes)?;
    assert_eq!(table.scalar::<u8>(1)?, Some(4));
    assert_eq!(table.table(2)?.unwrap().string(0)?, Some("Offline"));
    assert_eq!(codec.decode(&bytes)?, message);

    let empty = Envelope { serial: 28, event: None };
    assert_eq!(codec.decode(&codec.encode(&empty)?)?, empty);
    Ok(())
}
```

The table accessors use zero-based slots. Slot 1 holds the `Message` tag, 4. Slot 2 points to the `Note` table. The second envelope leaves the union absent.

See the [interoperability consumer](interop/src/main.rt) for complete table, struct, enum, map and union declarations.

## Borrowed reads and manual construction

`root` reads the header and checks the table and vtable extents. Subsequent accessors check offsets, alignment, field width, vector bounds, UTF-8 and terminators as applicable. The caller supplies the schema when using this low-level API. A buffer cannot tell a reader the intended type of a scalar.

- `table.scalar::<u32>(slot)?` returns an option. `table.get(slot, 10u32)?` substitutes a default.
- `table.string(slot)?`, `table.bytes(slot)?` and `table.table(slot)?` borrow the original storage.
- `table.vector::<i16>(slot)?`, `table.vector::<&str>(slot)?` and `table.vector::<Table>(slot)?` provide checked `get` and `iter` methods. A sorted vector of keyed tables supports `lookup_by_key(key_slot, "north")?`. Serde maps use key slot 0.
- `table.inline(slot, size, alignment)?` and `table.struct_vector(slot, stride, alignment)?` borrow padded struct bytes.

The [wire format](https://flatbuffers.dev/internals/) permits shared objects and vtables. Build children first and reuse their offsets within one builder. Omit absent fields. Passing a scalar to the builder always emits it, including zero.

```rattle
#![dialect(Rust)]

use rattle_flatbuffers::{Builder, Field, Result, root};

fn main() -> Result<()> {
    let mut b = Builder::new();
    let label = b.string("north")?;
    let samples = b.vector(&[2i16, -5])?;
    let record = b.table(&[Field::offset(0, label), Field::offset(1, samples)])?;
    let bytes = b.finish(record)?;
    let table = root(&bytes)?;
    assert_eq!(table.string(0)?, Some("north"));
    assert_eq!(table.vector::<i16>(1)?.unwrap().get(1)?, -5);
    Ok(())
}
```

Use `Builder::with_limit(max_bytes)` to bound output and `finish_with(root, options)` for a prefix or identifier. `Options::root` applies the matching framing checks.

## Framing, verification and limits

`codec.file_identifier(*b"READ")` writes and checks four bytes after the root offset. For schema export, use visible ASCII bytes without quotes or backslashes.

`codec.encode_into(&record, &mut out)` appends the same bytes as `codec.encode(&record)`. It leaves existing bytes intact on error. The byte limit applies to each appended buffer, including the identifier and any prefix.

`codec.size_prefixed(true)` makes ordinary encoding and decoding use a four-byte length prefix. A single-frame decoder checks the exact size. For a stream, use `codec.encode_frame_into`, `codec.decode_frame` or `codec.verify_frame`. Those methods always use a prefix. They update the output or cursor only after success. The low-level `split_size_prefixed` returns the complete frame and the remaining bytes. Keep the prefix attached during verification to preserve alignment.

`Codec::verify` traverses known fields and returns a borrowed table without building a Serde tree. It checks required fields, closed enums, unions, map ordering and fixed array lengths. Unknown fields have no wire type, so only their inline start can be checked. Derive `#[serde(deny_unknown_fields)]` to reject them. `Codec::decode` performs the same wire checks, then applies application conversions and custom Serde validation. Call it directly when you need an owned record.

`Codec::<T>::with_limits(limits)` sets per-operation budgets. Defaults allow 64 MiB of encoded data, 64 nested records (hard cap 128), 100,000 tables, one million slots and collection elements, and 64 MiB of expanded text and `Bytes` payloads. Every reference to a shared subtree counts. The root counts as depth one. Streaming budgets apply per frame. Low-level views check each access and leave traversal budgets to the caller.

Inspect `Error.kind`, `Error.slot`, `Error.offset` and `Error.path`. A byte offset includes the size prefix, if any. A path uses escaped JSON Pointer segments. Application-level conversion errors may have a path without a byte offset.
