# rattle_crypto_signature

Sign a byte string and verify the original bytes with a public key. The key's scheme fixes the hash, padding and signature format. The verifier takes no parameters from the message.

```rattle
#![dialect(Rust)]

use rattle_crypto_signature::{Error, SigningKey, VerificationKey};

fn main() -> Result<(), Error> {
    let signer = SigningKey::generate_p256()?;
    let public = signer.verification_key().components();
    let verifier = VerificationKey::new(signer.scheme(), public)?;
    let signature = signer.sign(b"example")?;
    verifier.verify(b"example", &signature)?;
    assert_eq!(verifier.verify(b"changed", &signature), Err(Error::InvalidSignature));
    Ok(())
}
```

Add `"//lib/cryptography/signature:rattle_crypto_signature"` and `"@rattle//library/std"` to `deps`. Hosted targets also set `cc_deps = []`. The Linux runtime needs Libgcrypt 1.10 or newer (`libgcrypt.so.20`). The [cryptography primitives](../README.md) can still be used independently.

## Choose a signature scheme

| Scheme | Hash | Wire format |
| --- | --- | --- |
| `Scheme::RsaPkcs1(hash)` | `Sha2::Sha256`, `Sha2::Sha384` or `Sha2::Sha512` | RSASSA-PKCS1-v1_5, modulus width |
| `Scheme::RsaPss(hash)` | Same choices, matching MGF1 and digest-length salt | RSASSA-PSS, modulus width |
| `Scheme::Ecdsa(Curve::P256)` | SHA-256 | 32-byte r followed by 32-byte s |
| `Scheme::Ecdsa(Curve::P384)` | SHA-384 | Two 48-byte integers |
| `Scheme::Ecdsa(Curve::P521)` | SHA-512 | Two 66-byte integers |

Pass a borrowed `PrivateKey` to `SigningKey::new(scheme, private)` or a trusted `PublicKey` to `VerificationKey::new(scheme, public)`. Constructors validate the components and own the resulting keys. To read a key document, use [rattle_keys](../keys/README.md) and pass `pem.private_key()?` or `pem.public_key()?`. Keep the PEM alive until the constructor returns. Hold on to the validated key to amortize import checks.

RSA uses shortest unsigned big-endian integers, a 2048–8192 bit modulus and an odd public exponent between 3 and the modulus, exclusive of the modulus. Private keys carry all [PKCS #1 two-prime CRT components](https://www.rfc-editor.org/rfc/rfc8017.html#section-3.2). EC scalars use the coordinate width. A supplied public point must match the scalar. Compressed and uncompressed SEC 1 inputs normalize to uncompressed points in `components()`.

## Implementation and checks

The existing SHA-2 primitives hash messages. Verified Garbage provides P-256 and P-384 public derivation and signature verification, and RSA verification for exponents below 2³³. Libgcrypt supplies [private signatures](https://www.gnupg.org/documentation/manuals/gcrypt/Cryptographic-Functions.html), key checks, point decoding, P-521 and RSA verification for wider exponents. Its [RSA factor ordering](https://www.gnupg.org/documentation/manuals/gcrypt/RSA-key-parameters.html) differs from PKCS #1. The adapter checks the original CRT values before normalizing their order. ECDSA uses deterministic nonces per [RFC 6979](https://www.rfc-editor.org/rfc/rfc6979.html).

Run `bazelisk test //lib/cryptography/signature:all //lib/jwt:all`. Tests cover the three RFC 6979 vectors for the matching hash widths, fixed-size signatures, malformed points, key pairing and independent two-way interoperability through the [JWT suite](../../jwt/guide.md).

## Caveats / Unsupported

- Linux x86-64-v3, matching the underlying assembly. The upstream proofs apply to particular assembly routines. They do not cover Libgcrypt, this FFI, key validation, the signature protocol or application behavior.
- Signing accepts two-prime RSA and the three named curves above. Only P-256 has a key generator here. There is no private key export, encrypted key loading, DER signature codec or prehashed signing API.
- A signing key can move to a worker thread. Its owner must serialize signing operations. Applications that customize [Libgcrypt initialization](https://www.gnupg.org/documentation/manuals/gcrypt/Initializing-the-library.html) should do so before starting workers.
- The adapter wipes its private serialization buffer and releases native handles. Callers own their original input and copies. No guarantee covers erasure of all temporary copies or page locking.
- Callers select the scheme and provision trusted keys. Public components alone do not establish an identity, certificate chain or key provenance.
