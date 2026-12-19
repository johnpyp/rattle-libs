# rattle_xxhash

```rattle
#![dialect(Rust)]

use rattle_xxhash::{Digest, Xxh3_128, xxh3_64};

fn main() {
    let mut hash = Xxh3_128::new();
    hash.update(b"a");
    hash.update(b"bc");
    assert_eq!(hash.digest64(), xxh3_64(b"abc"));
    assert_eq!(hash.finalize_hex(), Xxh3_128::digest_hex(b"abc"));
    assert_eq!(Xxh3_128::digest_hex(b"abc"), "06b05ab6733a618578af5f94892f3950");
}
```

Add `//lib/digest/xxhash:rattle_xxhash` and `@rattle//library/std` to `deps`.
Run the [example](examples/stream.rt) with `bazelisk run //lib/digest/xxhash:stream`.
This is a pure Rattle implementation of the non-cryptographic xxHash family.

| Stream | Integer function | Checkpoint | Canonical output |
| --- | --- | --- | --- |
| `Xxh32` | `xxh32(input, seed: u32)` | `digest32()` | 4 bytes |
| `Xxh64` | `xxh64(input, seed: u64)` | `digest64()` | 8 bytes |
| `Xxh3_64` | `xxh3_64(input)` | `digest64()` or `digest128()` | 8 bytes |
| `Xxh3_128` | `xxh3_128(input)` | `digest64()` or `digest128()` | 16 bytes |

`new()` and `digest(input)` select seed zero. Use `with_seed(seed)` to choose
another seed. Append bytes with `update` or `Write`. Checkpoints leave the
stream open. `finalize()` returns a fixed-size big-endian byte array and
`finalize_hex()` returns lowercase digits. `reset()` and `finalize_reset()`
keep the configured seed and secret. Import [`rattle_xxhash::Digest`](../core/README.md)
for `digest_hex`, `digest_reader`, `digest_reader_hex`, `update_reader` and `OUTPUT_SIZE`. All but the 128-bit
type also implement `std::hash::Hasher`.

## Stream a seeded checksum

Use `Write` when the producer already writes to an output stream. A
checkpoint reads the current numeric result without resetting the input.
To store or compare a wire digest, use its canonical big-endian bytes.

```rattle
#![dialect(Rust)]
use rattle_xxhash::{Xxh64, xxh64};
use std::io::{self, Write};

fn main() -> io::Result<()> {
    let seed = 2_654_435_761;
    let mut stream = Xxh64::with_seed(seed);
    assert_eq!(stream.digest64(), 0xac75fda2929b17ef);
    stream.write_all(b"head")?;
    assert_eq!(stream.digest64(), xxh64(b"head", seed));
    stream.write_all(b"body")?;
    assert_eq!(stream.finalize_reset(), xxh64(b"headbody", seed).to_be_bytes());
    assert_eq!(stream.finalize_hex(), "ac75fda2929b17ef");
    Ok(())
}
```

## XXH3 settings

Both integer functions have `_with_seed(input, seed)`, `_with_secret(input, secret)`
and `_with_secret_and_seed(input, secret, seed)` variants. In combined mode
the seed applies through 240 input bytes and the custom secret applies above
that length. This distinction also holds for an explicit zero seed.

A custom secret must hold at least 136 bytes or the call returns
`SecretTooShort`. One-shot functions borrow it. Streaming constructors
`with_secret` and `with_secret_and_seed` copy it once. Beyond the secret,
streaming retains up to 256 input bytes. Use `generate_secret(&mut buffer, bytes)`
to fill a custom secret or `generate_secret_from_seed(seed)` for the 192-byte
secret that seeded XXH3 uses for long messages.

## Exchange XXH3 results with a custom configuration

Choose the same configuration on both ends, including the distinction
between a secret alone and a secret with an explicit seed. This example
streams through the short-to-long transition, then checks that resetting
the message preserved both settings.

```rattle
#![dialect(Rust)]
use rattle_xxhash::{
    SecretTooShort, Xxh3_128, generate_secret, xxh3_128_with_secret_and_seed,
};

fn main() -> Result<(), SecretTooShort> {
    let mut secret = [0u8; 192];
    generate_secret(&mut secret, b"catalog shard 7")?;
    let seed = 17;
    let mut state = Xxh3_128::with_secret_and_seed(&secret, seed)?;
    let input = [0x5a; 1024];
    for n in [240, 241, 1024] {
        let message = &input[..n];
        for chunk in message.chunks(71) { state.update(chunk); }
        let expected = xxh3_128_with_secret_and_seed(message, &secret, seed)?;
        assert_eq!(state.finalize_reset(), expected.to_be_bytes());
    }
    assert!(Xxh3_128::with_secret(&secret[..135]).is_err());
    Ok(())
}
```

## Caveats / Unsupported

- xxHash is non-cryptographic even with a custom secret. Use a cryptographic
  MAC for authentication. The stream retains its configuration across resets
  and makes no guarantee of erasing secret bytes on drop.
- XXH3-64 can differ from the low half of XXH3-128 for inputs through
  240 bytes. Call `digest64()` on either stream to get the 64-bit algorithm.
- Streams accept whole bytes. The length contribution wraps modulo 2³²
  bytes for XXH32 and 2⁶⁴ bytes for XXH64 and XXH3. Updates continue at
  the boundary. A failed `update_reader` may leave a prefix in the stream.
- This port uses scalar code without CPU-specific SIMD dispatch. It
  supports cloning a live stream in memory and has no serialized state
  format or C ABI.

## Source and verification

Ported from Yann Collet's [xxHash v0.8.3 header](https://github.com/Cyan4973/xxHash/blob/e626a72bc2321cd320e953a0ccf1584cad60f363/xxhash.h)
under the [BSD 2-Clause license](LICENSE.xxhash). The scalar implementation
uses safe little-endian loads and native Rattle integer operations.

`bazelisk test //lib/digest/xxhash/...` runs the example, 268 reference cases,
streaming and reset tests, and proof mutations. The [verified helpers](stripes/src/lib.rt)
check copy counts, prefix lengths, the retained final window and the secret
cursor. The [AnTT model](stripes/proofs/Streaming.antt) proves that any valid
sequence of long-message cuts gives the same result as one pass for an
arbitrary deterministic stripe operation and finalizer on the same input.
The connection from the Rust-dialect loops to that model, byte copying,
mixing arithmetic and concrete digest outputs are tested and remain unproved.

For the full comparison, unpack [v0.8.3](https://github.com/Cyan4973/xxHash/releases/tag/v0.8.3)
and run the following from this repository's root.

```sh
bazelisk build //lib/digest/xxhash:interop
python3 lib/digest/xxhash/tests/reference.py /path/to/xxHash-0.8.3 bazel-bin/lib/digest/xxhash/interop
```

The [optional checker](tests/reference.py) verifies source hashes, reads all
45,787 upstream sanity vectors, and builds a temporary C oracle for extra
cases including a 4 GiB XXH32 stream. Append `--write` to refresh the checked-in
sample. The Bazel tests use checked-in fixtures and require no C oracle.
