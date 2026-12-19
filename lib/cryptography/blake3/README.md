# rattle_blake3

```rattle
#![dialect(Rust)]

use rattle_blake3::{Hasher, hash};
use std::io::{self, Read};

fn fingerprint(input: impl Read) -> io::Result<[u8; 96]> {
    let mut state = Hasher::new();
    state.update(b"example:").update_reader(input)?;

    let mut output = [0; 96];
    state.finalize_xof().fill(&mut output);
    assert_eq!(state.finalize(), output[..32]);
    Ok(output)
}

fn main() -> io::Result<()> {
    let output = fingerprint(&b"abc"[..])?;
    assert_eq!(hash(b"example:abc"), &output[..32]);
    Ok(())
}
```

Use `//lib/cryptography/blake3:rattle_blake3` and `@rattle//library/std`. The [streaming example](examples/stream.rt) uses the portable scalar implementation. [Provenance and licenses](PROVENANCE.md) record the upstream release and local changes.

| Purpose | One shot | Streaming constructor |
| --- | --- | --- |
| Unkeyed hash | `hash(input)` | `Hasher::new()` |
| Keyed tag | `keyed_hash(&key, input)` | `Hasher::new_keyed(&key)` |
| Context-specific key | `derive_key(context, material)` | `Hasher::new_derive_key(context)` |

Use a 32-byte key for keyed hashing. Use a distinct, fixed context string for each derivation purpose. `hash` and `keyed_hash` return `Hash`, with `as_bytes`, `to_hex` and strict `from_hex` for 64 hexadecimal digits. `derive_key` returns a 32-byte array.

- Import [`rattle_blake3::Digest`](../../digest/core/README.md) for the shared methods. `Hasher::digest`, `Hasher::digest_reader` and consuming `finalize` return 32-byte arrays. Use `digest_hex`, `digest_reader_hex` and `finalize_hex` for lowercase text.
- `snapshot` returns a `Hash` without consuming the state. `reset` and `finalize_reset` retain the configured mode and key, clear the message and reset any subtree offset.
- `Write` and `update_reader` accept streaming input. `finalize_xof` takes an independent snapshot. Use `OutputReader::fill` for exact output, or `Read` and `Seek` for windows.

## Check an official keyed vector

The key, context and input below are public
[reference data](tests/test_vectors.json). Use application-specific key
material and a distinct, fixed context for each real derivation purpose.
The hex decoder checks the whole 32-byte representation.

```rattle
#![dialect(Rust)]
use rattle_blake3::{Hash, HexError, Hasher, derive_key, keyed_hash};

fn main() -> Result<(), HexError> {
    let key = b"whats the Elvish word for friend";
    let message = [0, 1, 2];
    let expected = Hash::from_hex(
        "39e67b76b5a007d4921969779fe666da67b5213b096084ab674742f0d5ec62b9"
    )?;
    assert_eq!(keyed_hash(key, &message), expected);
    let mut stream = Hasher::new_keyed(key);
    stream.update(&message[..1]).update(&message[1..]);
    assert_eq!(stream.finalize_reset(), *expected.as_bytes());
    assert_eq!(stream.snapshot(), keyed_hash(key, b""));

    let context = "BLAKE3 2019-12-27 16:29:52 test vectors context";
    let derived = Hash::from_bytes(derive_key(context, &message));
    assert_eq!(derived.to_hex(),
        "440aba35cb006b61fc17c0529255de438efc06a8c9ebf3f2ddac3b5a86705797");
    Ok(())
}
```

## Read a window of extended output

A finalized output reader is independent of later writes to its source.
The window below spans the 64-byte output-block boundary in the official
empty-message vector. Seek directly to an offset to skip unwanted bytes.

```rattle
#![dialect(Rust)]
use rattle_blake3::Hasher;
use std::io::{self, Read, Seek, SeekFrom};

fn main() -> io::Result<()> {
    let mut state = Hasher::new();
    let mut reader = state.finalize_xof();
    state.update(b"abc");
    reader.seek(SeekFrom::Start(60))?;
    let mut window = [0u8; 16];
    reader.read_exact(&mut window)?;
    assert_eq!(window, [
        0x6c, 0x08, 0x24, 0x3a, 0x26, 0xf5, 0x48, 0x77,
        0x89, 0xe8, 0xf6, 0x60, 0xaf, 0xe6, 0xc9, 0x9e,
    ]);
    assert_eq!(state.finalize_hex(),
        "6437b3ac38465133ffb63b75273a8db548c558465d79db03fd359c6cd5bd9d85");
    Ok(())
}
```

## Verification

```sh
bazelisk test //lib/cryptography/blake3/...
bazelisk build //lib/cryptography/blake3:probe
python3 lib/cryptography/blake3/interop/compare.py bazel-bin/lib/cryptography/blake3/probe --differential
```

Bazel exercises the example, native API, recursive subtree assembly and all 35 official vectors with six fragmentation patterns in three modes. The optional differential check compiles the [same consumer](interop/probe.rt) against the pinned portable Rust crate and compares fixed output and XOF windows on 456 deterministic cases. Add `--offline` when Cargo has cached its dependencies.

The proof checker verifies the production [schedule](schedule/src/lib.rt) against [AnTT contracts](schedule/specs/Lib.antt). They cover length acceptance, pending block selection, bounded input progress, tree level selection and removal, and XOF cursor decomposition. [Separate proofs](schedule/proofs/Lib.antt) show uniqueness of the pending position, transitions between blocks and chunks, and how carries and folds change the occupied levels. [Mutation tests](schedule/mutations.txt) require the checker to reject broken scheduling rules.

## Caveats / Unsupported

- Messages can contain up to `u64::MAX` bytes. If a slice exceeds the message or subtree limit, `update` panics and `Write` rejects the entire slice with `InvalidInput`. A failed `update_reader` may leave a prefix in the state.
- **Bound XOF reads** with `take(n)` or a fixed buffer. Unrestricted `read_to_end` would try to reach `u64::MAX`, where `read` returns EOF. Oversized `fill` calls panic. End-relative and out-of-range seeks return `InvalidInput` without moving the cursor.
- For [subtrees](src/hazmat.rt), set the offset to a multiple of 1,024 bytes before writing. Use `finalize_non_root` for nonempty subtrees. Root output panics at nonzero offsets. Merge in canonical order with the same mode and key. Only the right edge can be short.
- Compression, buffer copies, outer loops, API wrappers and end-to-end digest equivalence remain outside the proof. There is no constant-time or key erasure guarantee.
- The single-threaded implementation requires Rattle std. It omits SIMD backends, mmap, Rayon and optional Rust trait integrations.
