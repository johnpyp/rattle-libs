# Compact UUIDs and v7 ordering

This private package supplies the [UUID library](../README.md) with its fixed-width Base62 codec and the arithmetic for its version 7 generator. Applications use `//lib/uuid:rattle_uuid` and `@rattle//library/std` in `deps`, with `cc_deps = []` and `proved = False` on the binary or test.

## Store a sortable text key

A compact UUID always occupies 22 ASCII bytes. Moving from 61 to 62 carries a digit from `z` to `10`. Leading zeroes keep both encodings the same length, so ordinary byte comparisons preserve the order.

```rattle
#![dialect(Rust)]

use rattle_uuid::{ParseError, Uuid};

fn main() -> Result<(), ParseError> {
    let last = Uuid::from_u128(61).compact();
    let next = Uuid::from_u128(62).compact();
    assert_eq!(last, "000000000000000000000z");
    assert_eq!(next, "0000000000000000000010");
    assert!(last < next);
    assert_eq!(Uuid::parse_compact(&next)?, Uuid::from_u128(62));

    assert!(Uuid::parse_compact("10").is_err());
    assert!(Uuid::parse_compact("zzzzzzzzzzzzzzzzzzzzzz").is_err());
    Ok(())
}
```

Choose a binary collation and retain every character. The alphabet orders digits, uppercase letters and lowercase letters in that sequence. Case folding can merge distinct keys. Some 22-digit strings exceed the maximum `u128`, including the all-`z` example.

## What the checker verifies

- The [codec](src/lib.rt) emits an array of exactly 22 digits. Its decoder walks a fixed-width array and checks digits and arithmetic overflow. The [order proofs](proofs/Order.antt) cover both round trips and order preservation.
- The [v7 arithmetic](src/v7.rt) combines 48 bits of Unix milliseconds and a 16-bit counter. Equal or decreasing timestamps advance the counter. A rollover advances the logical millisecond. The [v7 proofs](proofs/V7.antt) cover these transitions and packing the counter around the UUID version and variant.

Run `bazelisk build //lib/uuid/codec:rattle_uuid_codec` for the proof target and `bazelisk test //lib/uuid/...` for [mutation checks](mutations.sh), vectors, generation and interoperability.

## Caveats / Unsupported

The parent library checks input width and converts between text and arrays. Clock readings, randomness, atomic updates and those outer adapters are outside these proofs. UUID ordering gives no global creation order across processes. The compact representation is specific to this library. Use hyphenated UUIDs when a protocol expects standard text.
