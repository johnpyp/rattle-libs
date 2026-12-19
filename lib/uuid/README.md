# rattle_uuid

```rattle
#![dialect(Rust)]

use rattle_uuid::Uuid;

fn main() {
    let value = Uuid::now_v7();
    let compact = value.compact();
    assert_eq!(Uuid::parse_compact(&compact).unwrap(), value);
    println!("{value} {compact}");
}
```

Add `//lib/uuid:rattle_uuid` and `@rattle//library/std` to `deps`. Use `cc_deps = []` and `proved = False` on the consuming binary or test. Run the [example](examples/uuids.rt) with `bazelisk run //lib/uuid/examples:uuids`.

## Formats

For the [RFC 9562 v7 example](https://www.rfc-editor.org/rfc/rfc9562.html#appendix-A.6), each row represents exactly the same 128 bits.

| Write | Read | Result |
| --- | --- | --- |
| `value.to_string()` | `Uuid::parse_str` or `.parse::<Uuid>()` | `017f22e2-79b0-7cc3-98c4-dc0c0c07398f` |
| `value.compact()` | `Uuid::parse_compact` | `02p5oQZoHTv0zeY5yG21K3` |
| `value.simple()` | `Uuid::parse_simple` | `017f22e279b07cc398c4dc0c0c07398f` |
| `value.urn()` | `Uuid::parse_urn` | `urn:uuid:017f22e2-79b0-7cc3-98c4-dc0c0c07398f` |
| `value.braced()` | `Uuid::parse_braced` | `{017f22e2-79b0-7cc3-98c4-dc0c0c07398f}` |

Compact text uses exactly 22 **case-sensitive** digits from `0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz`. Keep leading zeroes. Use bytewise comparison or a binary database collation to preserve UUID order. The compact parser rejects overflow and every other width.

`as_bytes()` borrows the 16 network-order bytes. `from_bytes_le` and `to_bytes_le` handle the mixed byte order of Microsoft GUIDs. `hyphenated_bytes()` and `compact_bytes()` return fixed-size ASCII arrays without allocating.

The [compact key example](codec/README.md#store-a-sortable-text-key) shows how a Base62 carry affects lexicographic order and which 22-digit strings overflow.

## Import an event ID

Parsing accepts any well-formed 128-bit value. If the event format requires a version 7 timestamp, require `unix_ms()` to succeed. It checks the version and variant together.

```rattle
#![dialect(Rust)]

use rattle_uuid::{ParseError, Uuid};

fn main() -> Result<(), ParseError> {
    let event = Uuid::parse_str("017f22e2-79b0-7cc3-98c4-dc0c0c07398f")?;
    assert_eq!(event.unix_ms(), Some(1_645_557_742_000));
    assert_eq!(Uuid::parse_compact(&event.compact())?, event);

    let other = Uuid::parse_str("919108f7-52d1-4320-9bac-f847db4148a8")?;
    assert_eq!(other.unix_ms(), None);
    Ok(())
}
```

## Exchange binary GUIDs

An application reading a Microsoft GUID buffer needs to reverse the first three fields individually. The last eight bytes stay in place. Convert once at the boundary, then use the UUID in network order internally.

```rattle
#![dialect(Rust)]

use rattle_uuid::Uuid;

fn main() {
    let guid = [
        0x33, 0x22, 0x11, 0x00, 0x55, 0x44, 0x77, 0x66,
        0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
    ];
    let id = Uuid::from_bytes_le(guid);
    assert_eq!(id.to_string(), "00112233-4455-6677-8899-aabbccddeeff");
    assert_eq!(&id.as_bytes()[..4], &[0x00, 0x11, 0x22, 0x33]);
    assert_eq!(id.to_bytes_le(), guid);
}
```

## Choose a version

| Version | Constructors | Inputs |
| --- | --- | --- |
| 1, 6 | `now_v1`, `now_v6` or `new_v1`, `new_v6` | Generate a fresh random node and clock sequence, or pass a checked `Gregorian` time and six node bytes. Convert with `to_v1` and `to_v6`. |
| 2 | `new_v2` | Supply a Gregorian time, node, DCE domain and local ID. |
| 3, 5 | `new_v3`, `new_v5` | Pass a namespace and canonical name bytes, as in `Uuid::new_v5(&Uuid::NAMESPACE_DNS, b"www.example.com")`. DNS, URL, OID and X500 namespace constants are available. |
| 4 | `new_v4` or `from_v4` | Request OS randomness or supply 16 random bytes. |
| 7 | `now_v7`, `new_v7`, `from_v7` | Use the process sequence, supply Unix milliseconds, or supply both Unix milliseconds and ten random bytes. |
| 8 | `new_v8`, `new_v8_sha256` | Supply a custom payload or use the [SHA-256 naming example](https://www.rfc-editor.org/rfc/rfc9562.html#appendix-B.2). |

`Uuid::NIL` is the default and equals `Uuid::MIN`. `Uuid::MAX` has every bit set. `variant()` reports the layout family, `version()` reads the raw nibble, and `kind()` recognizes nil, max and versions 1–8 of the RFC variant.

## Generation

`now_v7` and `try_now_v7` share one atomic sequence per process. A 16-bit counter handles equal or decreasing timestamps. Rollover advances one logical millisecond. Each call puts 58 fresh random bits at the end.

Use `try_now_v1`, `try_new_v4`, `try_now_v6` or `try_now_v7` to handle generator failures. Their shorter counterparts panic on failure. Explicit inputs with out-of-range timestamps or sequences return errors.

## Integration and checks

The [optional Serde adapters](serde/README.md) support hyphenated text, compact text and network-order bytes. Import a module default such as `AsUuid` and use `#[serde(with = compact::optional)]` to override one field.

Run `bazelisk test //lib/uuid/...` for RFC vectors, concurrent generation, Python interoperability, [mutation tests](codec/mutations.sh) and the verified [codec](codec/src/lib.rt). Its proofs cover [both round trips and ordering](codec/proofs/Order.antt) and the [v7 counter and bit layout](codec/proofs/V7.antt). The atomic update, clock, OS random source and outer format adapters are outside the proof.

## Caveats / Unsupported

- Concurrent calls to `now_v7` and `try_now_v7` sort by their successful atomic update. Explicit timestamps bypass this sequence. There is no shared order across processes, forks or restarts. After a clock adjustment, `unix_ms()` can run ahead of wall time.
- Random generation uses Linux `getrandom` with no fallback. The live time-based generators fail if the clock precedes the Unix epoch. To encode a historical v1 or v6 time, use `Gregorian::from_unix`.
- Parsing checks the requested syntax and range. It accepts any 128-bit value, including reserved versions. Check `value.kind() == Some(Version::V7)` when a protocol requires v7. Parsers reject surrounding whitespace.
- The [DCE v2 layout](https://github.com/google/uuid/blob/master/dce.go) discards 32 timestamp bits and eight sequence bits. Times up to 429 seconds apart can produce the same UUID if the other retained fields match. Custom v8 payloads rely on the caller for uniqueness.
- UUIDs can expose time or local identity. Keep [credentials](https://www.rfc-editor.org/rfc/rfc9562.html#section-8) separate from identifiers.
