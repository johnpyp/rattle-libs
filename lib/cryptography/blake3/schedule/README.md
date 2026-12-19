# BLAKE3 block scheduling

The [public hasher](../README.md) keeps a full final block pending. A
snapshot at exactly 1,024 bytes must include that block as the end of the
message. Adding one more byte changes its role. These two
[official vectors](../tests/test_vectors.json) exercise that transition.

```rattle
#![dialect(Rust)]
use rattle_blake3::Hasher;

fn main() {
    let bytes: Vec<u8> = (0..1025).map(|i| (i % 251) as u8).collect();
    let mut state = Hasher::new();
    for block in bytes[..1024].chunks(64) { state.update(block); }
    assert_eq!(state.snapshot().to_hex(),
        "42214739f095a406f3fc83deb889744ac00df831c10daa55189b5d121c855af7");
    state.update(&bytes[1024..]);
    assert_eq!(state.finalize_hex(),
        "d00278ae47eb27b34faecf67b4fe263f82d5412916c1ffd97c8cb7fb814b8444");
}
```

Use `//lib/cryptography/blake3:rattle_blake3` and `@rattle//library/std`.
Only that package can depend directly on `rattle_blake3_schedule`.

## Contracts

The checked [production functions](src/lib.rt) cover length admission,
the pending block, nonempty progress after admission and the occupied
tree levels. For 1,024 bytes, `pending` identifies chunk 0, block 15 and
64 occupied bytes. An output reader instead treats position 64 as the
start of output block 1. See the [contracts](specs/Lib.antt) and
[transition proofs](proofs/Lib.antt). Run
`bazelisk test //lib/cryptography/blake3/...` for the checks and vectors.

## Caveats / Unsupported

Compression, byte copying, the surrounding loops and complete digest
equivalence remain outside these proofs. The parent library's
[licenses and provenance](../PROVENANCE.md) apply here too.
