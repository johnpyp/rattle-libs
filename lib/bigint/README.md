# rattle_bigint

Use signed integers larger than a machine word. Add `//lib/bigint:rattle_bigint` to `deps`.

```rattle
#![dialect(Rust)]

use rattle_bigint::{BigInt, ParseError};

fn main() -> Result<(), ParseError> {
    let bytes = BigInt::from_str_radix("10000000000000001", 16)?;
    let (pages, tail) = bytes.checked_div_rem(&BigInt::from(4096)).unwrap();
    assert_eq!(pages.to_string(), "4503599627370496");
    assert_eq!(tail, BigInt::one());
    assert_eq!((pages << 12) + tail, bytes);
    Ok(())
}
```

Run the [example](examples/pages.rt) with `bazelisk run //lib/bigint/examples:pages`.

## Arithmetic and conversions

- Parse decimal with `text.parse::<BigInt>()` or choose a radix from 2 through 36 with `BigInt::from_str_radix`. Input accepts a sign and ASCII digits in either case. `to_str_radix` uses lowercase.
- Operators accept borrowed and owned integers. Division truncates toward zero and the remainder follows the dividend’s sign. `checked_div_rem` returns `None` for a zero divisor.
- `bits()` measures the magnitude. `signed_bits()` includes a sign bit. Bitwise operations and right shifts use sign extension. `as_signed(width)` and `as_unsigned(width)` interpret the low bits at a chosen width.
- `BigInt::from_f64` accepts only finite integral numbers. `to_f64` rounds to nearest, ties to even, with infinities on overflow. `cmp_f64` compares exactly and returns `None` for NaN.

## Count possible labels under a storage limit

Forty decimal positions allow 10⁴⁰ strings when leading zeroes count. A caller can ask for that count under a fixed magnitude budget and handle the case where the result is too large.

```rattle
#![dialect(Rust)]

use rattle_bigint::BigInt;

fn main() {
    let alphabet = BigInt::from(10);
    assert!(alphabet.checked_pow(40, 128).is_none());

    let labels = alphabet.checked_pow(40, 256).unwrap();
    assert_eq!(labels.bits(), 133);
    assert_eq!(labels.to_string(), format!("1{}", "0".repeat(40)));
    assert!(labels.to_u64().is_none());
}
```

`bits()` counts the magnitude alone. To choose storage for both positive and negative values, use `signed_bits()`. The checked operations bound their result. Also limit the amount of input accepted by your parser.

## Read a signed 12-bit measurement

A device can pack a two’s-complement value into the low 12 bits of a larger word. The high nibble here carries unrelated flags. Recover the signed measurement, then check the 12 bits you would write back.

```rattle
#![dialect(Rust)]

use rattle_bigint::{BigInt, ParseError};

fn main() -> Result<(), ParseError> {
    let frame = BigInt::from_str_radix("aff6", 16)?;
    let sample = frame.as_signed(12);
    assert_eq!(sample, BigInt::from(-10));
    assert_eq!(sample.as_unsigned(12).to_str_radix(16).as_deref(), Some("ff6"));
    Ok(())
}
```

## Caveats / Unsupported

- Bound untrusted input lengths, shift counts and widths before allocating. `checked_mul`, `checked_pow` and `checked_shl` take a maximum result magnitude in bits. Ordinary operators have no allocation budget, and `/` and `%` panic on zero.
- String conversion accepts no whitespace, prefixes or separators. A parse error distinguishes an empty number, an invalid digit and an unsupported base.
- Computation time depends on the values. The implementation is intended for general arithmetic and has no constant-time guarantees or formal proof.

Run `bazelisk test //lib/bigint/...` for native tests and a deterministic comparison with Python integers. The library itself depends only on the Rattle standard library.
