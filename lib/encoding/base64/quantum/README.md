# rattle_base64_quantum

Use `//lib/encoding/base64/quantum:rattle_base64_quantum` for allocation-free operations on one group of three bytes or four six-bit digits. The [complete codec](../README.md) exposes the same functions as `rattle_base64::quantum`.

```rattle
#![dialect(Rust)]

use rattle_base64_quantum::{canonical, digit, encoded_len, join, layout, split, symbol};

fn main() {
    let (a, b, c, d) = split(251, 255, 0);
    assert_eq!((a, b, c, d), (62, 63, 60, 0));
    assert_eq!(join(a, b, c, d), (251, 255, 0));
    assert_eq!(symbol(a, true), Some(b'-'));
    assert_eq!(digit(b'/', true), None);
    assert_eq!(encoded_len(2, true), Some(4));
    assert_eq!(layout(3, true), Some((2, 1)));
    assert!(canonical(3, c));
    assert!(!canonical(3, c + 1));
}
```

## Checked operations

- `symbol(value, url)` and `digit(byte, url)` select the URL-safe alphabet when `url` is true. They return `None` for values outside the selected alphabet. Padding is handled separately.
- `split` and `join` preserve all 24 bits with the most significant digit first. For a short group, fill missing bytes or digits with zero. `join` uses only the low six bits of each argument.
- `encoded_len(bytes, padded)` returns `None` on overflow. `layout(symbols, padded)` takes the number of non-padding characters and returns the decoded byte count and required padding count. One leftover character is invalid.
- `canonical(symbols, last)` checks the value of the final sextet. Two trailing digits require four zero bits, three require two. Pass zero for an empty input.

The checker establishes both directions of the conversion, positional order and the exact length formulas. For `n` bytes, unpadded text occupies `ceil(8n / 6)` characters and padded text occupies `4 × ceil(n / 3)`. The implementation avoids overflowing intermediate products.

Run `bazelisk build //lib/encoding/base64/quantum:rattle_base64_quantum` to check the [production contracts](src/lib.rt) against the [specification](specs/Lib.antt) and [independent laws](proofs/Lib.antt). Run `bazelisk test //lib/encoding/base64/quantum:mutations_test` to test rejection of [known faults](mutations.txt), including paired changes to the code and specification.

## Caveats / Unsupported

These functions operate on one quantum or on counts. The caller must validate every ASCII byte and compare the actual padding count with the required one. Use `rattle_base64::decode` for complete values. The proof excludes lookup table construction, buffer traversal and allocation.
