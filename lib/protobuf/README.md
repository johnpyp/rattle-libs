# rattle_protobuf

Use the same Rattle records for structured text and binary Protocol Buffers. Add `//lib/protobuf:rattle_protobuf`, `//lib/serde:rattle_serde` and `@rattle//library/std` to your dependencies. The runtime needs only Serde and the standard library. It runs without `protoc` or generated bindings.

```rattle
#![dialect(Rust)]

use rattle_protobuf::{Codec, Result};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe, Debug, PartialEq)]
struct Reading {
    #[serde(id = 1)]
    station: u32,
    #[serde(id = 2, hint = "protobuf:sint32")]
    changes: Vec<i32>,
    #[serde(id = 3)]
    estimated: Option<bool>,
}

fn main() -> Result<()> {
    let codec = Codec::<Reading>::new()?;
    let reading = Reading {
        station: 7,
        changes: vec![-1, 0, 1],
        estimated: Some(false),
    };
    let bytes = codec.encode(&reading)?;
    assert_eq!(bytes, vec![8, 7, 18, 3, 1, 0, 2, 24, 0]);
    assert_eq!(codec.decode(&bytes)?, reading);
    print!("{}", codec.proto_file("weather.v1")?);
    Ok(())
}
```

The generated definition can go straight to another language's Protobuf compiler.

```proto
syntax = "proto3";

package weather.v1;

message Reading {
  uint32 station = 1;
  repeated sint32 changes = 2;
  optional bool estimated = 3;
}
```

Field numbers are the contract. Set a stable `#[serde(id = ...)]` on each field and enum variant that occupies a wire number. Renaming a field or moving it in the declaration keeps the wire number. Never reuse deleted numbers. Schema checks reject missing numbers, duplicate tags, zero field tags and the reserved field range 19000 through 19999.

## Choose an API

| Task | Call |
| --- | --- |
| Read or write one message | `decode::<Reading>(&bytes)?` and `encode(&reading)?` |
| Reuse the schema | `let codec = Codec::<Reading>::new()?;` |
| Append to a buffer | `codec.encode_into(&reading, &mut bytes)?` |
| Process a stream | `codec.encode_length_delimited_into(&reading, &mut bytes)?` and `codec.decode_length_delimited(&mut input)?` where `input: &[u8]` |
| Edit and forward newer records | `decode_preserving::<Reading>(&bytes)?`, edit `record.value`, then `encode_preserving(&record)?` |
| Share a schema | `proto_file::<Reading>("weather.v1")?` |
| Inspect arbitrary binary records | Iterate `wire::Reader::new(&bytes)?`, then inspect `field.number`, `field.value` and `field.raw()` |

Streams use a varint payload length before each message. A failed read leaves the input slice unchanged. Failed appends roll back the new bytes. The [station example](examples/src/main.rt) combines a reusable stream buffer, a native date-time field and a renamed key. Run `bazelisk run //lib/protobuf/examples:station` to print its schema.

See the [field and compatibility guide](guide.md) for concrete type mappings, maps, `oneof`, unknowns, limits and diagnostics.

## Forward a field your relay does not know

A sender has added an optional alarm flag. An older relay only needs to change the station number. Keep the decoded wrapper while editing its typed value so the receiver still sees the sender’s explicit `false`.

```rattle
#![dialect(Rust)]

use rattle_protobuf::{Result, decode, decode_preserving, encode, encode_preserving};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe)]
struct RelayView {
    #[serde(id = 1)]
    station: u32,
}

#[derive(Serde, Describe)]
struct Report {
    #[serde(id = 1)]
    station: u32,
    #[serde(id = 2)]
    alarm: Option<bool>,
}

fn main() -> Result<()> {
    let sent = encode(&Report { station: 7, alarm: Some(false) })?;
    let mut relay = decode_preserving::<RelayView>(&sent)?;
    relay.value.station = 9;
    let forwarded = encode_preserving(&relay)?;

    let received = decode::<Report>(&forwarded)?;
    assert_eq!(received.station, 9);
    assert_eq!(received.alarm, Some(false));
    Ok(())
}
```

Encoding only `relay.value` would discard field 2. At the receiver the absent flag would decode to `None`, which can mean “no alarm reading available.” Use this pattern for edits that leave repeated children in their original positions.

## Caveats / Unsupported

- The typed codec targets proto3 records. It exports definitions from Rattle types. For an existing `.proto` file or service, use [the generator](codegen/README.md) with `protoc` or a descriptor set. The codec has no RPC layer, ProtoJSON mapping or proto2 extension registry. Keep retired names and numbers reserved in the published schema.
- Plain scalars lose the distinction between absent and default. Use `Option<T>` to preserve an explicit zero, false or empty string. Explicit null fails. Wrap nested or optional collections in a message. Map keys use strings in Rattle, with [key hints](guide.md#field-mappings) for integer and boolean keys.
- `decode` skips unknown fields by default. Use `decode_preserving` when forwarding. Retained data on repeated messages follows the element index, so reordering children can attach it to the wrong child. Keep the original bytes for exact replay, or call `discard_unknown()` before restructuring the record.
- Declared enum numbers must be nonnegative and fit `i32`. A closed enum rejects unknown numbers. Add the [unnumbered catch-all](guide.md#presence-enums-and-alternatives) for open enums, including unknown negative codes.
- Integers wider than 64 bits need a custom representation. Generated proto3 declarations cannot enforce fixed array lengths or narrow integer ranges. Export rejects `protobuf:required` and name collisions.

## Verification

Run `bazelisk test //lib/protobuf/...` for deterministic generators, malformed input, typed consumers and schema evolution. The optional interoperability check brings its own Linux x86-64 `protoc` and Python `protobuf` peer.

```sh
bazelisk test //lib/protobuf/interop:interop_test
```

The [check](interop/check.py) asks `protoc` to encode and decode an independent [telemetry schema](interop/telemetry.proto), compares an exact binary sample, verifies 1,026 framed packets with generated Python classes and compiles the Rattle-exported definitions. It checks field descriptors as well as values.

The typed API draws on [prost](https://docs.rs/prost/latest/prost/). The native Rattle implementation follows the [official wire format](https://protobuf.dev/programming-guides/encoding/) and [proto3 guide](https://protobuf.dev/programming-guides/proto3/).
