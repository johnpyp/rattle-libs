# rattle_digest_core

```rattle
#![dialect(Rust)]

use rattle_digest_core::Digest;
use std::io::{self, Write};

// An example checksum that wraps after 255.
#[derive(Default)]
struct Sum(u8);

impl Write for Sum {
    fn write(&mut self, bytes: &[u8]) -> io::Result<usize> {
        for &byte in bytes {
            self.0 = self.0.wrapping_add(byte);
        }
        Ok(bytes.len())
    }

    fn flush(&mut self) -> io::Result<()> { Ok(()) }
}

impl Digest for Sum {
    type Output = [u8; 1];
    const OUTPUT_SIZE: usize = 1;

    fn finalize(self) -> Self::Output { [self.0] }
}

fn main() -> io::Result<()> {
    let input = &b"abc"[..];
    assert_eq!(Sum::digest(input), [0x26]);
    assert_eq!(Sum::digest_reader(input)?, [0x26]);
    assert_eq!(Sum::digest_hex(input), "26");
    assert_eq!(Sum::digest_reader_hex(input)?, "26");
    Ok(())
}
```

Use `//lib/digest/core:rattle_digest_core` with `@rattle//library/std` for a portable interface. The [example](examples/stream.rt) implements a checksum using just these dependencies. The [digest library](../README.md) provides ready-made algorithms.

Implement `Default` for the initial unkeyed state, `Write` for streaming input and `Digest` for fixed output. Set `OUTPUT_SIZE` to the canonical byte length of every `Output`. A fixed-size array works directly. Override `digest` for a specialized one-shot path.

- `digest` hashes a byte slice. `digest_hex` encodes the same result in lowercase, retaining any optimized implementation of `digest`.
- `digest_reader` and `digest_reader_hex` start a new message and read through EOF. Both propagate read and write failures.
- `update` and `update_reader` append to an existing state. Consume it with `finalize` for bytes or `finalize_hex` for text. All three hex methods use the [shared hex encoder](../../encoding/hex/README.md).
- Use `D: Digest<Output = [u8; 32]>` when a caller needs an exact array type. `D: CryptographicDigest` additionally requires the implementer to opt into the cryptographic family.

## Read exactly one framed record

A reader may contain several adjacent messages. `Read::take` prevents
reading into the next message, but an early EOF still looks like a normal
end of input. Check the byte count before accepting a digest. This example
uses the [portable BLAKE3 implementation](../../cryptography/blake3/README.md).
Add `//lib/cryptography/blake3:rattle_blake3` alongside the core target.

```rattle
#![dialect(Rust)]
use rattle_blake3::Hasher;
use rattle_digest_core::Digest;
use std::io::{self, Read};

fn record<D: Digest>(source: &mut impl Read, len: u64) -> io::Result<D::Output> {
    let mut state = D::new();
    let n = io::copy(&mut source.take(len), &mut state)?;
    if n != len {
        return Err(io::Error::new(io::ErrorKind::UnexpectedEof, "Short record."));
    }
    Ok(state.finalize())
}

fn main() -> io::Result<()> {
    let mut source = &b"abcnext"[..];
    let digest = record::<Hasher>(&mut source, 3)?;
    assert_eq!(digest, Hasher::digest(b"abc"));
    assert_eq!(source, b"next");
    assert!(record::<Hasher>(&mut source, 5).is_err());
    Ok(())
}
```

## Feed a configured implementation

The default `digest_reader` starts from `Default`. To retain a particular
seed, pass an existing state into your generic consumer. The code below
uses `//lib/digest/xxhash:rattle_xxhash` and the reference XXH64 checksum
of an empty message with seed 2,654,435,761.

```rattle
#![dialect(Rust)]
use rattle_digest_core::Digest;
use rattle_xxhash::Xxh64;
use std::io::{self, Read};

fn finish<D: Digest>(mut hash: D, input: impl Read) -> io::Result<String> {
    hash.update_reader(input)?;
    Ok(hash.finalize_hex())
}

fn main() -> io::Result<()> {
    let hash = Xxh64::with_seed(2_654_435_761);
    assert_eq!(finish(hash, io::empty())?, "ac75fda2929b17ef");
    Ok(())
}
```

## Caveats / Unsupported

- Implementers must keep `OUTPUT_SIZE` equal to `output.as_ref().len()` and preserve partial blocks across `flush`. The compiler accepts these declarations independently. Require an exact `Output` array type when its width matters.
- `CryptographicDigest` is an open marker. Callers still choose which implementations and output lengths to trust.
- One-shot and reader methods start with the default configuration. For a key or seed, construct the configured state first and use `update` or `update_reader`. Reset behavior is specific to each algorithm.
- Reader helpers run through EOF. Bound an unending source with `Read::take`. A failed `update_reader` may already have consumed a prefix. Use `write_all` to handle length errors on slices. The default `update` panics on a rejected write.
- The trait accepts whole bytes and produces a fixed output. Algorithms with extendable output expose separate readers.
