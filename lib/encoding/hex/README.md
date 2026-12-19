# rattle_hex

Add `//lib/encoding/hex:rattle_hex` for a standalone hexadecimal codec. Its only dependencies are the standard library and the [checked pair routines](pair/README.md). The [combined encoding library](../README.md) exposes the same API as `rattle_encoding::hex`.

## Parse an RGB color

A color field takes exactly six digits after the `#` marker. Keep the marker in the application grammar. A three-byte buffer alone would also accept shorter colors, so check the digit count before decoding.

```rattle
#![dialect(Rust)]

use rattle_hex as hex;

fn main() -> Result<(), hex::Error> {
    let digits = "#00aBff".strip_prefix('#').unwrap();
    let mut rgb = [0u8; 3];
    assert_eq!(digits.len(), hex::encoded_len(rgb.len()).unwrap());
    assert_eq!(hex::decode_into(digits, &mut rgb)?, 3);
    assert_eq!(rgb, [0, 171, 255]);
    assert_eq!(hex::UPPER.encode(&rgb), "00ABFF");

    let bad = hex::decode_into("FFxBFF", &mut rgb);
    assert_eq!(bad, Err(hex::Error::InvalidByte { index: 2 }));
    assert_eq!(rgb, [0, 171, 255]);
    Ok(())
}
```

The error offset counts bytes from the start of the slice passed to `decode_into`. Add one when highlighting the digit in the original field with its leading `#`.

## Buffers and variants

`encode`, `append` and `encode_into` use lowercase letters. Use `UPPER` for uppercase. Decoding accepts either case, even in one pair. `decoded_len` validates the input. Both `decode_append` and `decode_into` leave the destination unchanged on error. All lengths and offsets count bytes.

For parsing a single escape, `rattle_hex::pair::decode(b'4', b'1')` returns `Ok(65)`. Its error is the local offset of the first invalid digit. The [pair API](pair/README.md) is also available without the outer codec.

The [example](../examples/hex.rt) accepts a complete value on standard input. Run `printf '48656C6c6F' | bazelisk run //lib/encoding/examples:hex -- --decode` to print `Hello`.

## Caveats / Unsupported

Inputs must contain complete pairs without prefixes, whitespace or separators. Rattle verifies the digit, pair and size operations. The outer buffer loops, allocation and error-to-offset conversion are tested separately.
