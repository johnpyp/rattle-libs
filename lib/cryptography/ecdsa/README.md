# rattle_crypto_ecdsa

Sign a message and verify it with the matching public key. Each curve fixes its hash, key width and signature format.

```rattle
#![dialect(Rust)]

use rattle_crypto_ecdsa::p256;
use std::error::Error;

fn main() -> Result<(), Box<dyn Error>> {
    let signer = p256::PrivateKey::generate()?;
    let message = b"approve build 42";
    let signature = signer.sign(message)?;
    assert!(p256::verify(signer.public_key(), message, &signature));
    assert!(!p256::verify(signer.public_key(), b"approve build 43", &signature));
    Ok(())
}
```

Use `//lib/cryptography:rattle_crypto_ecdsa` and `@rattle//library/std` in the target’s dependencies. A hosted binary sets `cc_deps = []` and `proved = False`. The [umbrella library](../README.md) also exposes these modules under `ecdsa`.

## Choose a curve

| Module | Hash | Scalar | Digest | Uncompressed point | Compressed point | Signature |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `p256` | SHA-256 | 32 | 32 | 65 | 33 | 64 |
| `p384` | SHA-384 | 48 | 48 | 97 | 49 | 96 |
| `p521` | SHA-512 | 66 | 64 | 133 | 67 | 132 |

All sizes are bytes. The signature is a fixed-width big-endian pair `r || s`, as used by [JOSE](https://www.rfc-editor.org/rfc/rfc7518.html#section-3.4). The output of [RFC 6979](https://www.rfc-editor.org/rfc/rfc6979.html#section-3.2) signing is deterministic for a given key and message. If your input is an ASN.1 [ECDSA-Sig-Value](https://www.rfc-editor.org/rfc/rfc3279.html#section-2.2.3), use `verify_der` with the digest.

## Sign an existing digest

A producer can hash input incrementally and pass the digest directly. The verifier below receives a compressed SEC 1 public key through a trusted channel. Add `//lib/cryptography:rattle_crypto_sha2` to use `Sha512`.

```rattle
#![dialect(Rust)]

use rattle_crypto_ecdsa::p521;
use rattle_crypto_sha2::Sha512;
use std::error::Error;

fn main() -> Result<(), Box<dyn Error>> {
    let signer = p521::PrivateKey::generate()?;
    let mut hash = Sha512::new();
    hash.update(b"invoice ");
    hash.update(b"349");
    let digest: p521::Digest = hash.finalize();
    let signature = signer.sign_digest(&digest)?;
    let compressed = p521::compress_public_key(signer.public_key()).ok_or("invalid key")?;
    let public = p521::normalize_point(&compressed).ok_or("invalid point")?;
    assert!(p521::verify_digest(&public, &digest, &signature));
    assert_eq!(signature, signer.sign(b"invoice 349")?);
    Ok(())
}
```

`normalize_point` accepts compressed or uncompressed points and validates them before returning the uncompressed `Point`. For fixed-size arrays, use `validate_public_key`, `compress_public_key` and `decompress_public_key` directly. All reject invalid encodings or points outside the curve.

Use `PrivateKey::from_bytes(&scalar)` to import a fixed-width big-endian scalar. It returns `None` if the upstream public-key routine rejects the scalar. For caller-owned storage, `public_key(&scalar)` and `sign_digest(&scalar, &digest)` operate on borrowed arrays. [PEM and DER readers](../keys/README.md) provide the serialized components. Match the curve identifier before choosing a module. If the document supplies a public point, check it against the derived point.

## Use a separate key for agreement

This local exchange derives matching key material. A real protocol must authenticate the peer and bind its transcript and roles to key derivation. Add `//lib/cryptography:rattle_crypto_core` and `//lib/cryptography:rattle_crypto_sha2`.

```rattle
#![dialect(Rust)]

use rattle_crypto_core::constant_time_eq;
use rattle_crypto_ecdsa::p384::PrivateKey;
use rattle_crypto_sha2::HkdfSha384;
use std::error::Error;

fn main() -> Result<(), Box<dyn Error>> {
    let alice = PrivateKey::generate()?;
    let bob = PrivateKey::generate()?;
    let a = alice.exchange(bob.public_key()).ok_or("invalid peer")?;
    let b = bob.exchange(alice.public_key()).ok_or("invalid peer")?;
    let info = b"local example v1";
    let left = HkdfSha384::new(&[], a.as_bytes()).expand_key::<32>(info)?;
    let right = HkdfSha384::new(&[], b.as_bytes()).expand_key::<32>(info)?;
    assert!(constant_time_eq(left.as_bytes(), right.as_bytes()));
    Ok(())
}
```

## Verification and provenance

This wrapper follows [Verified Garbage 0.1.1’s EC bindings](https://github.com/pyca/verified-garbage/tree/5e994175760f86828b6b6b503ad7bd97ba4969dc/src/ec), distributed under [Apache-2.0 or BSD-3-Clause](../vendor/LICENSE). Rattle calls the [imported assembly](../vendor/README.md) directly. The signing routine receives the matching six-word HMAC table from the SHA-2 family.

Run `bazelisk test //lib/cryptography:rattle_crypto_ecdsa_test //lib/cryptography:linked_ecdsa_test`. The linked check compares the imported code and tables with the pinned release. The functional tests use [public fixtures](https://github.com/pyca/verified-garbage/tree/5e994175760f86828b6b6b503ad7bd97ba4969dc/vectors) for each curve.

- `*_sign.txt` contains the order, private scalar, uncompressed point and expected signatures for “sample” and “test” from [RFC 6979 Appendix A.2.5 through A.2.7](https://www.rfc-editor.org/rfc/rfc6979.html#appendix-A.2.5).
- `*_cdh.txt` contains 25 NIST CAVP exchanges. Each peer also passes through SEC 1 compression and decompression.
- `*_verify.txt` contains 15 NIST signature cases, checked as both fixed-width and DER.

## Caveats / Unsupported

- The native implementation requires hosted Linux x86-64-v3. SHA-256 uses SHA-NI when available. See [CPU and ABI conditions](../vendor/README.md#cpu-and-abi).
- The selected hash for each curve is fixed. Signing emits only the fixed-width representation. The API does not accept hybrid points or points at infinity.
- Key generation needs operating-system randomness. Signing can fail for an invalid scalar or an exhausted upstream candidate bound. Timing can depend on the number of candidates tried. Point conversion operates on public data.
- The wrapper wipes its 64-byte-aligned working buffers and uses `Secret` for private key and agreement storage. Caller-owned inputs and previous copies remain the caller’s responsibility.
- Upstream proofs cover the selected assembly under its contracts. The Rattle wrapper, key sampling, digest selection, DER decoding, CPU dispatch, linker and application protocol are outside those proofs.
