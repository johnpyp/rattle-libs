# rattle_encoding

Add `//lib/encoding:rattle_encoding` to use both [RFC 4648](https://www.rfc-editor.org/rfc/rfc4648.html) codecs. A module’s free functions use lowercase hexadecimal or standard padded Base64.

```rattle
#![dialect(Rust)]

use rattle_encoding::{base64, hex};

fn main() {
    let bytes = [251, 255];
    assert_eq!(hex::encode(&bytes), "fbff");
    assert_eq!(hex::UPPER.encode(&bytes), "FBFF");
    assert_eq!(hex::decode("fBff").unwrap(), bytes);
    assert_eq!(base64::encode(&bytes), "+/8=");
    assert_eq!(base64::URL_SAFE_NO_PAD.encode(&bytes), "-_8");
    assert_eq!(base64::unurl(b"-_8").unwrap(), bytes);
}
```

## Choosing a dependency

Each codec also ships separately. Its checked core has no dependency on the buffer API.

| Format | Standalone codec | Checked primitives |
| --- | --- | --- |
| Hexadecimal | [`//lib/encoding/hex:rattle_hex`](hex/README.md) | [`hex::pair`](hex/pair/README.md) maps an ASCII pair to a byte and back, and checks size arithmetic. |
| Base64 | [`//lib/encoding/base64:rattle_base64`](base64/README.md) | [`base64::quantum`](base64/quantum/README.md) maps both alphabets, packs sextets and checks lengths, padding counts and unused bits. |

## Buffers

Both modules expose the same default operations. Use `hex::UPPER` for uppercase encoding or [select the Base64 alphabet and padding](base64/README.md#variants) required by your protocol.

| Operation | Result |
| --- | --- |
| `encode(bytes)`, `decode(input)` | A string or a fallible byte vector. Decoders accept text and raw bytes. |
| `encoded_len(n)`, `decoded_len(input)` | Checked size or overflow, and the exact byte count after full validation. |
| `append(out, bytes)`, `decode_append(out, input)` | Extend an existing string or byte vector. |
| `encode_into(bytes, out)`, `decode_into(input, out)` | Return the number of bytes written into a slice. Its unused suffix stays intact. |

Errors leave the destination unchanged. Each codec has its own typed `Error` with zero-based byte offsets for invalid characters.

## Checks

Run `bazelisk test //lib/encoding/...` for the production contracts, proof mutations, buffer tests and Python interoperability. The [hex](hex/pair/proofs/Lib.antt) and [Base64](base64/quantum/proofs/Lib.antt) laws cover both directions of the fixed-width conversions. Tests exercise all 65,536 input digit pairs for hex and all 65,536 two-byte Base64 tails in each variant.

## Caveats / Unsupported

- The checked cores cover individual conversions and lengths. Lookup table generation, buffer iteration, allocation and error propagation have separate tests.
- Decoders require complete values without prefixes, separators or whitespace. Base64 rejects noncanonical padding and unused bits.
- Each call starts a fresh value. Appending separate Base64 encodings of `b"a"` and `b"b"` produces `YQ==Yg==`. Encode `b"ab"` together for a single value.
