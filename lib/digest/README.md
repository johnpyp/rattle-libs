# rattle_digest

Use the algorithm type to choose a hash. Import `Digest` for the shared one-shot, reader and streaming methods.

```rattle
#![dialect(Rust)]

use rattle_digest::{Digest, Sha256};
use std::io;

fn main() -> io::Result<()> {
    let data = &b"abc"[..];
    let raw: [u8; 32] = Sha256::digest(data);
    assert_eq!(Sha256::digest_reader(data)?, raw);

    let expected = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
    assert_eq!(Sha256::digest_hex(data), expected);
    assert_eq!(Sha256::digest_reader_hex(data)?, expected);
    Ok(())
}
```

Add `//lib/digest:rattle_digest` and `@rattle//library/std` to `deps`. Set `cc_deps = []` and `proved = False` on binaries and tests that use the combined library. For a smaller dependency graph, choose a standalone target below.

## Choose the output

Every fixed-output type below provides the same operations. The raw result is a fixed-size byte array. Hexadecimal output preserves leading zeroes.

| Input | Canonical bytes | Lowercase hexadecimal string |
| --- | --- | --- |
| Byte slice | `D::digest(data)` | `D::digest_hex(data)` |
| Reader through EOF | `D::digest_reader(input)?` | `D::digest_reader_hex(input)?` |
| A state you configured and updated | `state.finalize()` | `state.finalize_hex()` |

The slice and reader methods start a fresh default state. To keep a key, seed or prefix, call `state.update(bytes)` or `state.update_reader(reader)?` on an existing state. Both one-shot forms use the algorithm’s specialized implementation when available.

```rattle
#![dialect(Rust)]

use rattle_digest::{Blake3, Digest, Sha256, Xxh3_128};
use std::io;

fn main() -> io::Result<()> {
    let input = &b"abc"[..];
    println!("SHA-256  {}", Sha256::digest_reader_hex(input)?);
    println!("BLAKE3   {}", Blake3::digest_reader_hex(input)?);
    println!("XXH3-128 {}", Xxh3_128::digest_reader_hex(input)?);
    Ok(())
}
```

Run `bazelisk run //lib/digest:fingerprint` for this [example](src/fingerprint.rt). The [portable traits](core/README.md) also accept downstream implementations. Each standalone target re-exports `Digest`.

| Family | Types | Standalone Bazel target |
| --- | --- | --- |
| SHA-2 | `Sha224`, `Sha256`, `Sha384`, `Sha512`, `Sha512_224`, `Sha512_256` | `//lib/cryptography:rattle_crypto_sha2` |
| SHA-3 and BLAKE2 | `Sha3_224`, `Sha3_256`, `Sha3_384`, `Sha3_512`, `Blake2b<N>`, `Blake2s<N>` | `//lib/cryptography:rattle_crypto_hashes` |
| BLAKE3 | `Blake3`, the portable library’s `Hasher` | `//lib/cryptography/blake3:rattle_blake3` |
| xxHash | `Xxh32`, `Xxh64`, `Xxh3_64`, `Xxh3_128` | `//lib/digest/xxhash:rattle_xxhash` |
| Legacy | `Md5`, `Sha1` | `//lib/digest:rattle_digest_legacy` |

For fixed-width cryptographic inputs, constrain both the family and output type. The same consumer accepts SHA-256, SHA3-256, BLAKE2b configured for 32 bytes and BLAKE3.

```rattle
#![dialect(Rust)]

use rattle_digest::{Blake2b, CryptographicDigest, Sha256};

fn id<D: CryptographicDigest<Output = [u8; 32]>>(data: &[u8]) -> [u8; 32] {
    D::digest(data)
}

fn main() {
    assert_eq!(id::<Sha256>(b"abc"), Sha256::digest(b"abc"));
    assert_eq!(id::<Blake2b<32>>(b"abc"), Blake2b::<32>::digest(b"abc"));
}
```

## Read only the required extended output

A protocol can request a fixed prefix of a SHAKE stream. This example
reads the first 32 bytes of the empty-message SHAKE256 vector in two
pieces. The second read continues exactly where the first stopped.
Add `//lib/encoding/hex:rattle_hex` to display a caller-chosen output buffer as hex.

```rattle
#![dialect(Rust)]
use rattle_digest::Shake256;
use rattle_hex as hex;
use std::io::{self, Read};

fn main() -> io::Result<()> {
    let mut reader = Shake256::new().finalize_xof();
    let mut prefix = [0u8; 32];
    reader.read_exact(&mut prefix[..13])?;
    reader.squeeze(&mut prefix[13..]);
    assert_eq!(hex::encode(&prefix),
        "46b9dd2b0ba88d13233b3feb743eeb243fcd52ea62b81b82b50c27646ed5762f");
    Ok(())
}
```

For one output buffer, `Shake128::digest(data, &mut bytes)` and
`Shake256::digest(data, &mut bytes)` avoid a separate reader. BLAKE3
supports both fixed and [seekable extended output](../cryptography/blake3/README.md).

## Match a legacy format

The standalone `//lib/digest:rattle_digest_legacy` target has no native
dependency. Its `Md5` and `Sha1` types support the same digest methods
for existing formats such as [UUIDv3 and UUIDv5](../uuid/src/names.rt).
These public `abc` cases show the exact formats to compare.

```rattle
#![dialect(Rust)]
use rattle_digest_legacy::{Digest, Md5, Sha1};
use std::io::{self, Write};

fn main() -> io::Result<()> {
    assert_eq!(Md5::digest_reader_hex(&b"abc"[..])?, "900150983cd24fb0d6963f7d28e17f72");
    let mut state = Sha1::new();
    state.write_all(b"ab")?;
    state.write_all(b"c")?;
    assert_eq!(state.finalize_reset(), Sha1::digest(b"abc"));
    assert_eq!(Sha1::digest_hex(b"abc"), "a9993e364706816aba3e25717850c26c9cd0d89d");
    assert_eq!(state.finalize_hex(), Sha1::digest_hex(b""));
    Ok(())
}
```

## Caveats / Unsupported

- The combined target links the native SHA-2 and hash families even when a program uses only one type. It requires hosted Linux x86-64-v3. SHA-256 uses CPUID to select SHA instructions or AVX2. For Rattle-only builds, depend directly on the traits, BLAKE3, xxHash or legacy targets. See [CPU requirements and proof boundaries](../cryptography/vendor/README.md).
- Use [MD5](https://www.rfc-editor.org/rfc/rfc6151.html#section-2) and [SHA-1](https://www.nist.gov/news-events/news/2022/12/nist-retires-sha-1-cryptographic-algorithm) only for legacy interoperability. xxHash is a non-cryptographic checksum. These types implement `Digest` and do not implement `CryptographicDigest`.
- BLAKE2b accepts 1–64 output bytes and BLAKE2s accepts 1–32. Construction panics outside those ranges. The output size configures the algorithm. A shorter digest can differ from a prefix of a longer one.
- Input consists of whole bytes. SHA-1, SHA-224 and SHA-256 accept fewer than 2⁶⁴ bits. SHA-384 and the SHA-512 variants use a 64-bit byte counter. MD5 encodes the low 64 bits of the bit count. Use `Write::write_all` to handle a rejected write. `update` panics at the limit.
- Reader helpers use bounded memory and run through EOF. A failed `update_reader` may leave a prefix in the state. SHAKE output never reaches EOF, so use `read_exact`, `squeeze` or `Read::take` with a chosen length.
- Unkeyed hashes cannot authenticate a sender. For HMAC, key derivation and other keyed operations see [cryptography](../cryptography/README.md#choose-a-library).

Run `bazelisk test //lib/digest/... //lib/cryptography/...` for known answers, length and chunk boundaries, reader failures, interoperability and linked assembly checks.
