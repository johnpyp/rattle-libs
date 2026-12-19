# rattle_base64

Add `//lib/encoding/base64:rattle_base64` for strict RFC 4648 Base64. The [combined encoding library](../README.md) re-exports it as `rattle_encoding::base64`.

```rattle
#![dialect(Rust)]

use rattle_base64::{append, decode, Error, URL_SAFE_NO_PAD};

fn main() -> Result<(), Error> {
    let mut uri = String::from("data:text/plain;base64,");
    append(&mut uri, b"hello");
    assert_eq!(uri, "data:text/plain;base64,aGVsbG8=");
    assert_eq!(decode("aGVsbG8=")?, b"hello");

    let mut wire = [0; 8];
    let used = URL_SAFE_NO_PAD.encode_into(&[251, 255], &mut wire)?;
    assert_eq!(&wire[..used], b"-_8");

    let mut decoded = Vec::new();
    URL_SAFE_NO_PAD.decode_append(&mut decoded, &wire[..used])?;
    assert_eq!(decoded, [251, 255]);
    Ok(())
}
```

## Variants

Choose the alphabet and padding separately. Padding is required whenever a padded variant has an incomplete final group. A bare variant rejects every `=`.

| Variant | Encoding of `[251, 255]` |
| --- | --- |
| `STANDARD` | `+/8=` |
| `STANDARD_NO_PAD` | `+/8` |
| `URL_SAFE` | `-_8=` |
| `URL_SAFE_NO_PAD` | `-_8` |

All [buffer operations](../README.md#buffers) are available on each variant. The module functions default to `STANDARD` except for `url` and `unurl`, which use `URL_SAFE_NO_PAD`. All decoders accept both text and byte slices.

## Decode a fixed-size field

A two-byte buffer sets an upper bound. Check the returned length when a field requires exactly two bytes.

```rattle
#![dialect(Rust)]

use rattle_base64::{Error, URL_SAFE_NO_PAD};

fn main() -> Result<(), Error> {
    let mut field = [0; 2];
    assert_eq!(URL_SAFE_NO_PAD.decode_into("-_8", &mut field)?, field.len());
    assert_eq!(field, [251, 255]);
    assert_eq!(URL_SAFE_NO_PAD.decode_into("-_9", &mut field), Err(Error::NonZeroPadBits));
    assert_eq!(field, [251, 255]);
    assert_eq!(URL_SAFE_NO_PAD.decode_into("AA", &mut field)?, 1);
    Ok(())
}
```

The [example](../examples/base64.rt) reads one complete value from standard input. Run `printf hello | bazelisk run //lib/encoding/examples:base64 -- --url-safe --no-pad` to print `aGVsbG8`.

## Caveats / Unsupported

- Only the four standard variants above are supported. There are no custom alphabets, MIME line wrapping, whitespace skipping or streaming state.
- The [checked quantum routines](quantum/README.md) define both lookup tables’ entries, the packing and the tail checks. Tests cover table construction, slicing, output lengths and preservation of caller-owned buffers.
