# Retaining the last XXH3 stripe

A full staging buffer holds four 64-byte stripes. One more byte cannot
supply a complete final stripe, so the [stream](../src/xxh3/stream.rt)
keeps the last 64 buffered bytes. This public example compares both
integer widths before and after that split.

```rattle
#![dialect(Rust)]
use rattle_xxhash::{Xxh3_128, xxh3_64, xxh3_128};

fn main() {
    let bytes: Vec<u8> = (0..321).map(|i| (i % 251) as u8).collect();
    let mut state = Xxh3_128::new();
    let mut start = 0;
    for end in [256, 257, 321] {
        state.update(&bytes[start..end]);
        assert_eq!(state.digest64(), xxh3_64(&bytes[..end]));
        assert_eq!(state.digest128(), xxh3_128(&bytes[..end]));
        start = end;
    }
}
```

Use `//lib/digest/xxhash:rattle_xxhash` and `@rattle//library/std`.
The parent package alone can import `rattle_xxhash_stripes`.

## Contracts

[Checked arithmetic](src/lib.rt) bounds copy lengths and finds the largest
whole-stripe prefix that leaves the requested reserve. A full staging
buffer retires 192 bytes when fewer than 64 new bytes follow, otherwise
all 256. The [secret cursor contract](specs/Lib.antt) checks the minimum
136-byte secret, 8-byte steps and wrap to offset zero. Run
`bazelisk test //lib/digest/xxhash/...` for the proofs, mutations and vectors.

## Caveats / Unsupported

The [streaming theorem](proofs/Streaming.antt) relates valid chunkings in
an abstract model using the same deterministic operations. The production
loop's connection to that model, byte copies and concrete mixing operations
are tested separately. xxHash is non-cryptographic. See the
[parent's source and license](../README.md#source-and-verification).
