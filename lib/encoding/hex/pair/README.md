# rattle_hex_pair

`//lib/encoding/hex/pair:rattle_hex_pair` checks the production operations used by [rattle_hex](../README.md). Import this small dependency directly to work with individual bytes.

```rattle
#![dialect(Rust)]

use rattle_hex_pair::{decode, encode};

fn main() {
    assert_eq!(encode(175, true), (b'A', b'F'));
    assert_eq!(decode(b'a', b'F'), Ok(175));
    assert_eq!(decode(b'1', b'?'), Err(1));
}
```

## What the checker verifies

The [implementation](src/lib.rt) has four public functions for working with fixed-width byte pairs.

| Function | Contract |
| --- | --- |
| `encode(byte, upper)` | Return the high digit followed by the low digit, in the requested case. |
| `decode(first, second)` | Accept either case and return a byte, or report the first bad digit at offset 0 or 1. |
| `encoded_len(bytes)` | Double the count, returning `None` on overflow. |
| `pair_count(digits)` | Halve an even count and reject odd lengths. |

Run `bazelisk build //lib/encoding/hex/pair:rattle_hex_pair` to check the [contracts](specs/Lib.antt) and [proofs](proofs/Lib.antt). Run `bazelisk test //lib/encoding/...` for the [mutation checks](mutations.txt), exhaustive byte-pair tests and interoperability tests.

## Caveats / Unsupported

The proof covers the digit, pair and length routines. The [outer codec](../src/lib.rt) handles allocation, destination preservation and converting a pair-local error to a full input offset. Those properties have separate tests.
