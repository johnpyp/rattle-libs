# rattle_cbor

Use the same [Serde](../serde/README.md) record for a binary file and a network message. Wrap opaque data in `Bytes` to send a CBOR byte string.

```rattle
#![dialect(Rust)]

use rattle_cbor::{Bytes, Result, Serde, from_slice, to_vec};

#[derive(Debug, PartialEq, Serde)]
struct Reading {
    id: u32,
    sample: Bytes,
    units: Option<String>,
}

fn main() -> Result<()> {
    let reading = Reading {
        id: 42,
        sample: Bytes(vec![0, 128, 255]),
        units: None,
    };
    let bytes = to_vec(&reading)?;
    assert_eq!(from_slice::<Reading>(&bytes)?, reading);
    println!("{bytes:02x?}");
    Ok(())
}
```

Add `//lib/cbor:rattle_cbor` and `@rattle//library/std` to your Bazel dependencies. Set `proved = False` and `cc_deps = []` on the binary or test. Run `bazelisk run //lib/cbor/examples:reading` for the [example](examples/reading.rt). The first byte is `a2` for a two-entry map. The absent `units` field disappears. The sample starts with `43` for three bytes. A plain `Vec<u8>` would produce an array of integers.

## Choose an API

| Task | Call |
| --- | --- |
| Read one typed item and check for trailing data | `from_slice::<Reading>(bytes)?` or `from_reader::<Reading>(reader)?` |
| Write one typed item | `to_vec(&reading)?` or `to_writer(writer, &reading)?` |
| Read an arbitrary item | `parse(bytes)?` returns a native `Value` |
| Require the default deterministic encoding | `parse_deterministic(bytes)?` |
| Convert a record to or from an editable tree | `to_value(&reading)?` and `from_value::<Reading>(&tree)?` |
| Encode a native value | `tree.encode()?` or `encoder.encode(&tree)?` |
| Read consecutive items | `Decoder::new(reader)`, then `read::<Reading>()?` or `read_value()?` |

Records use text keys. Renames, aliases, field defaults, `#[serde(flatten)]` and `#[serde(deny_unknown_fields)]` follow the [shared derive](../serde/guide.md). Choose `Optional<T>` for an omittable field whose present value must decode as `T`. Use `Presence<T>` to distinguish absence, null and a value. A unit variant encodes as its name and a payload variant as a single-entry map.

## Read a sequence

[CBOR Sequences](https://www.rfc-editor.org/rfc/rfc8742.html#section-2) concatenate complete items without delimiters. This program reads two independently encoded values from a single buffer.

```rattle
#![dialect(Rust)]

use rattle_cbor::{Decoder, Result, to_writer};

fn main() -> Result<()> {
    let mut bytes = Vec::new();
    to_writer(&mut bytes, &42u32)?;
    to_writer(&mut bytes, &"ready")?;
    let mut stream = Decoder::new(bytes.as_slice());
    assert_eq!(stream.read::<u32>()?, Some(42));
    assert_eq!(stream.read::<String>()?.as_deref(), Some("ready"));
    assert_eq!(stream.read_value()?, None);
    Ok(())
}
```

Each call stops at the end of its item. A clean EOF returns `None`, and a truncated item returns `ErrorKind::Eof`. A wire error or unsupported CBOR feature stops the decoder. After an item parses successfully, a Serde type mismatch leaves the next item readable. Use a buffered reader for sockets or files. The single-item `from_reader` checks for EOF and can block on an open stream.

## Handle semantic tags and non-text keys

`Value::Map` holds pairs in encounter order. Keys can themselves be maps, arrays, tagged values or byte strings. `Value::Tag` keeps the tag number and its payload intact. This example reads an application-defined tag and decodes only the selected payload into a typed array.

```rattle
#![dialect(Rust)]

use rattle_cbor::{Result, Value, from_value, parse, to_value};

fn main() -> Result<()> {
    let record = Value::tagged(60_000, to_value(&[7u16, 42])?);
    let bytes = record.encode()?;
    let Value::Tag(60_000, payload) = parse(&bytes)? else { panic!() };
    assert_eq!(from_value::<[u16; 2]>(&payload)?, [7, 42]);
    Ok(())
}
```

## Check whether a stored record needs rewriting

A cache can receive equivalent maps in different byte orders. Use `parse_deterministic` to check the supplied bytes. To normalize accepted CBOR, parse it normally and encode the native value with the default encoder.

```rattle
#![dialect(Rust)]

use rattle_cbor::{Encoder, Result, parse, parse_deterministic};

fn main() -> Result<()> {
    // Two one-letter text keys, z then a.
    let received = [0xa2, 0x61, b'z', 1, 0x61, b'a', 2];
    assert!(parse_deterministic(&received).is_err());

    let record = parse(&received)?;
    let normalized = record.encode()?;
    assert_eq!(normalized, [0xa2, 0x61, b'a', 2, 0x61, b'z', 1]);
    assert!(parse_deterministic(&normalized).is_ok());

    let ordered = Encoder::new().preserve_order().encode(&record)?;
    assert_eq!(ordered, received);
    Ok(())
}
```

`preserve_order` reproduces this input because only its key order changed. To forward arbitrary bytes unchanged, keep the original buffer. Re-encoding can also change integer widths and indefinite-length containers.

## Wire choices

- The default follows [RFC 8949 core deterministic encoding](https://www.rfc-editor.org/rfc/rfc8949.html#section-4.2.1). It uses definite lengths, the smallest argument widths and bytewise lexicographic ordering of encoded keys. This can differ from length-first sorting on mixed-key maps.
- To match a format with a break-terminated outer map in producer order, use `Encoder::new().preserve_order().indefinite_root().to_vec(&record)?`. The first option keeps the supplied order in every map. The second affects only an outer array or map. Readers accept indefinite arrays, maps, bytes and text. Each text chunk must be valid UTF-8.
- Typed integers through `u128` and `i128` stay exact. Values outside the basic range of −2⁶⁴ through 2⁶⁴−1 use tags 2 and 3. Native trees retain arbitrary bignums as tagged bytes. Use `Value::from(n)` for an `i128` or `u128` and `as_i128()` or `as_u128()` for checked extraction.
- Binary floats use the shortest exact binary16, binary32 or binary64 width. Signed zero, infinities and NaN payloads survive native decoding. Serde lexical decimal fractions use tag 4 with an integer exponent and coefficient. For example, `1.25` becomes `[-2, 125]` under tag 4. The reader can return the equivalent spelling `125e-2`.
- Both readers reject duplicate map keys. The [generic key rules](https://www.rfc-editor.org/rfc/rfc8949.html#section-5.6.1) distinguish integers from floats, compare both floating zeroes equally and ignore the order of nested map entries.

## Limits and errors

`Limits::default()` permits 32 MiB, 1,048,576 values and 64 nesting levels **per item**. Arrays, maps, tags and indefinite strings consume a level. Keys, tags and chunks count as values. The nesting ceiling is 128. For example, `Limits { max_bytes: 4096, ..Limits::default() }.from_slice::<Reading>(bytes)?` bounds one reading. Use `with_limits(limits)` on an encoder or sequence decoder for the same policy.

`error.kind` identifies wire, limit, I/O and Serde failures. `error.offset` gives a zero-based byte position when available. For typed failures, `error.pointer()` gives the field and array path, with a missing field located at its nearest existing parent.

## Caveats / Unsupported

- A typed read buffers one bounded item. The typed model supports text-keyed maps, bignums fitting a 128-bit magnitude, decimal fractions and the self-described CBOR tag 55799. Use `parse` for other semantic tags, non-text keys, undefined or unassigned simple values. The native parser leaves tag-specific validity checks to the application.
- Re-encoding can change widths, map order and string chunk boundaries. Preserve the original bytes when their exact representation matters. The deterministic check compares against the default encoder, leaving explicit native tags intact.
- Decimal coefficients must fit an unsigned 128-bit magnitude and exponents must fit a basic CBOR integer. Conversion to a requested float can round. Use tagged bytes for larger integers.
- `to_writer` validates and buffers the complete item before writing. An I/O failure can leave a partial item in the sink. The caller controls flushing. In-memory tree construction with `to_value` has no byte budget.

## Verify

`bazelisk test //lib/cbor/...` runs [standards and malformed-input cases](src/tests/standards.rt), typed and streaming tests, and an [independent consumer](examples/exchange.rt) checked against a fixed Python fixture and binary16 values. To reproduce the additional generated exchange with Python's `cbor2` 5.7.1 installed, run

```sh
bazelisk build //lib/cbor/examples:exchange
python3 lib/cbor/examples/check.py bazel-bin/lib/cbor/examples/exchange --cbor2
```
