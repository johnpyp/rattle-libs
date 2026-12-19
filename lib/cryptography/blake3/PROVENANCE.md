# BLAKE3 source and licenses

This Rattle port adapts [BLAKE3 1.8.9](https://github.com/BLAKE3-team/BLAKE3/tree/3d2992d47ca48a023da9f20dd458d1dadc3ab895) by Jack O'Connor, Samuel Neves and the BLAKE3 contributors. The published [blake3 crate](https://crates.io/crates/blake3/1.8.9) records commit `3d2992d47ca48a023da9f20dd458d1dadc3ab895` in its Cargo VCS metadata.

The upstream license choices and their original texts are [CC0-1.0](LICENSE_CC0), [Apache-2.0](LICENSE_A2) or [Apache-2.0 WITH LLVM-exception](LICENSE_A2LLVM).

- [compress.rt](src/compress.rt) adapts the portable mixing function, rounds, message schedules, flags and compression output from [src/portable.rs](https://github.com/BLAKE3-team/BLAKE3/blob/3d2992d47ca48a023da9f20dd458d1dadc3ab895/src/portable.rs) and [src/lib.rs](https://github.com/BLAKE3-team/BLAKE3/blob/3d2992d47ca48a023da9f20dd458d1dadc3ab895/src/lib.rs).
- The [streaming code](src/lib.rt), [hash conversions](src/hash.rt), [output reader](src/reader.rt) and [subtree operations](src/hazmat.rt) follow the public Rust API, [hazmat module](https://github.com/BLAKE3-team/BLAKE3/blob/3d2992d47ca48a023da9f20dd458d1dadc3ab895/src/hazmat.rs) and [reference implementation](https://github.com/BLAKE3-team/BLAKE3/blob/3d2992d47ca48a023da9f20dd458d1dadc3ab895/reference_impl/reference_impl.rs). The port uses Rattle's digest traits, a fixed array indexed by occupied tree levels, a checked [block schedule](schedule/src/lib.rt) and a cached XOF block.
- [test_vectors.json](tests/test_vectors.json) is an unmodified copy of the [upstream vectors](https://github.com/BLAKE3-team/BLAKE3/blob/3d2992d47ca48a023da9f20dd458d1dadc3ab895/test_vectors/test_vectors.json). The separate differential test builds the pinned Rust crate only when requested.

| Input | SHA-256 |
| --- | --- |
| `blake3-1.8.9.crate` | `68fe79e887dd9b3d00ffb29973ff39df3d99b81e6fefbde49636989bd56264d6` |
| `src/portable.rs` | `85ed8cd8f601e6801c0a26358c7ac70e29759445cfe39c584f40af072a201601` |
| `src/lib.rs` | `26dac771e08ac47b9ad25f56d58e9cd2e1ce68fce3ebb201031ec1c276ab31c7` |
| `src/hazmat.rs` | `e7f62a675a73c586e5e22086c84d0a4d16cdd62a976ee526c8392b2a18968d77` |
| `reference_impl/reference_impl.rs` | `6e89a18be72e3c4d838644e1796e04d896cb4a16bd7bb803d4380d7a363fbfd2` |
| `test_vectors/test_vectors.json` | `dcb91ea8accc77e6d6e632af7cdc1a99a9f3ae78cf648da595c7d064db32f624` |
