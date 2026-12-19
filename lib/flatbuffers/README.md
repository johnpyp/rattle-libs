# rattle_flatbuffers

Read one field from borrowed bytes, decode an owned record or export a schema for another language. Add `//lib/flatbuffers:rattle_flatbuffers`, `//lib/serde:rattle_serde` and `@rattle//library/std` to your Bazel dependencies. The native Rattle runtime needs no generated bindings or `flatc`.

```rattle
#![dialect(Rust)]

use rattle_flatbuffers::{Codec, Result};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe, Debug, PartialEq)]
struct Reading {
    #[serde(id = 1)]
    station: u32,
    #[serde(id = 2)]
    samples: Vec<i16>,
    #[serde(id = 3)]
    estimated: Option<bool>,
}

fn main() -> Result<()> {
    let codec = Codec::<Reading>::new()?.file_identifier(*b"READ");
    let reading = Reading {
        station: 7,
        samples: vec![-4, 8, 12],
        estimated: Some(false),
    };
    let mut bytes = Vec::new();
    codec.encode_into(&reading, &mut bytes)?;

    // Read one value directly from the buffer.
    let table = codec.verify(&bytes)?;
    let samples = table.vector::<i16>(1)?.unwrap();
    assert_eq!(samples.get(2)?, 12);
    assert_eq!(table.scalar::<bool>(2)?, Some(false));

    // Decode a complete record when ownership is useful.
    assert_eq!(codec.decode(&bytes)?, reading);
    print!("{}", codec.fbs_file("weather.v1")?);
    Ok(())
}
```

Run [this example](examples/src/main.rt) with `bazelisk run //lib/flatbuffers/examples:readings`. It emits a standalone schema.

```fbs
namespace weather.v1;

table Reading {
  station:uint (id: 0);
  samples:[short] (id: 1, required);
  estimated:bool = null (id: 2);
}

root_type Reading;
file_identifier "READ";
```

**Serde IDs start at 1. FlatBuffers slots start at 0.** A field keeps its slot when you move it or change its name. Keep old IDs reserved. Non-optional references are required, and optional scalars preserve explicit zero and false.

## Choose an API

| Task | Call |
| --- | --- |
| Write or read one unframed record | `encode(&value)?` and `decode::<Reading>(&bytes)?` |
| Check the reachable schema and borrow the root | `verify::<Reading>(&bytes)?` |
| Compile the schema once | `Codec::<Reading>::new()?` |
| Publish a schema | `fbs_file::<Reading>("weather.v1")?` |
| Read a stream of length-prefixed records | `codec.decode_frame(&mut input)?` or `codec.verify_frame(&mut input)?` |
| Append using the codec’s framing options | `codec.encode_into(&value, &mut bytes)?` |
| Append a size-prefixed frame | `codec.encode_frame_into(&value, &mut bytes)?` |
| Inspect selected fields using an external schema | `root(&bytes)?` or `size_prefixed_root(&bytes)?`, followed by checked accessors |
| Assemble a buffer by hand | Build leaves with [`Builder`](src/build.rt), then parent tables and the root |

The free functions use default limits and unprefixed buffers without a required identifier. Use a configured codec for the `READ` file above. See the [field and compatibility guide](guide.md) for inline structs, maps, unions, options, limits and error paths.

## Route the first frame and decode the next

Suppose a receiver reads two size-prefixed events into one buffer. It can inspect the first event’s station number without allocating its label, then decode the second into an owned record. A partial frame should stay in the input until the receiver has more bytes.

```rattle
#![dialect(Rust)]

use rattle_flatbuffers::{Codec, Result};
use rattle_serde::{Describe, Serde};

#[derive(Serde, Describe)]
struct Event {
    #[serde(id = 1)]
    station: u32,
    #[serde(id = 2)]
    label: String,
}

fn main() -> Result<()> {
    let codec = Codec::<Event>::new()?.file_identifier(*b"EVNT");
    let mut bytes = Vec::new();
    for station in [7, 9] {
        let event = Event { station, label: format!("station-{station}") };
        codec.encode_frame_into(&event, &mut bytes)?;
    }

    let mut input = bytes.as_slice();
    let first = codec.verify_frame(&mut input)?;
    assert_eq!(first.scalar::<u32>(0)?, Some(7));

    let short = &input[..input.len() - 1];
    let mut partial = short;
    assert!(codec.verify_frame(&mut partial).is_err());
    assert_eq!(partial, short);

    let second = codec.decode_frame(&mut input)?;
    assert_eq!(second.label, "station-9");
    assert!(input.is_empty());
    Ok(())
}
```

The prefix counts bytes after the prefix itself. Verification checks the known schema and file identifier before advancing the slice. Inspect [error details](guide.md#framing-verification-and-limits) before retrying. More input can complete a short frame, but it cannot repair an invalid table.

## Caveats / Unsupported

- The runtime uses **32-bit offsets** and a table root. The typed codec defaults to 64 MiB per buffer. [Configure limits](guide.md#framing-verification-and-limits) for larger inputs up to `i32::MAX` bytes, or split the data into frames.
- `encode_into` follows the codec’s framing options. By default, appended buffers have no length prefix. Keep their byte ranges or use `encode_frame_into` for a stream of records.
- Both append methods build a complete buffer before changing the destination. Existing bytes survive errors. Set a separate budget for the accumulated output.
- `fbs_file` exports a schema. There is no `.fbs` or binary reflection schema importer. To read an existing format, match its slots, widths, defaults and required fields in your record, or use the [borrowed accessors](guide.md#borrowed-reads-and-manual-construction) with the original schema.
- `root` checks fields as you access them. Use `verify::<T>` to traverse all known fields or `decode::<T>` to run custom Serde conversions too. Typed decoding allocates an owned record and drops unknown fields. Keep the original buffer for lossless forwarding, or use `#[serde(deny_unknown_fields)]` to reject unexpected slots.
- An omitted scalar reads as its schema default. Use `Option<T>` to distinguish absence from an explicit zero. `Presence::Null` fails to encode. Wrap nested vectors, optional elements and optional map values in tables. Maps require unique, sorted string keys.
- Unit enums support unsigned 8-, 16- or 32-bit IDs. Closed enums and unions reject unknown tags. A [catch-all variant](guide.md#presence-and-evolution) can preserve unknown enum IDs. Unions accept table payloads only and occupy two slots. Wrap a union in a table to store it in a vector.
- Table fields of type `[T; N]` export as vectors, so other readers must check the length themselves. Use an inline struct for a fixed wire layout. Integers wider than 64 bits and date-time values need a [Serde field adapter](../serde/guide.md#change-a-fields-wire-type).

## Check interoperability

Run `bazelisk test //lib/flatbuffers/...` for native tests. The optional [cross-language check](interop/check.py) uses `flatc` and the Python and Rust FlatBuffers runtimes, tested with 26.12.11. It generates bindings in a temporary directory, verifies both framing modes, and exchanges randomized records between Python, Rattle and Rust. Put `flatc` and Cargo on PATH and use Python with the `flatbuffers` package installed.

```sh
bazelisk build //lib/flatbuffers/interop:exchange
python3 lib/flatbuffers/interop/check.py --cases 1024
```
