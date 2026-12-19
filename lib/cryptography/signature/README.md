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

Add `"//lib/cryptography/signature:rattle_crypto_signature"` and `"@rattle//library/std"` to `deps`. Hosted targets also set `cc_deps = []`. The [cryptography primitives](../README.md) link the pinned assembly directly. No system cryptography library is required.

## Choose a signature scheme

| Scheme | Hash | Wire format |
| --- | --- | --- |
| `Scheme::RsaPkcs1(hash)` | `Sha2::Sha256`, `Sha2::Sha384` or `Sha2::Sha512` | RSASSA-PKCS1-v1_5, modulus width |
| `Scheme::RsaPss(hash)` | Same choices, matching MGF1 and digest-length salt | RSASSA-PSS, modulus width |
| `Scheme::Ecdsa(Curve::P256)` | SHA-256 | 32-byte r followed by 32-byte s |
| `Scheme::Ecdsa(Curve::P384)` | SHA-384 | Two 48-byte integers |
| `Scheme::Ecdsa(Curve::P521)` | SHA-512 | Two 66-byte integers |

Pass a borrowed `PrivateKey` to `SigningKey::new(scheme, private)` or a trusted `PublicKey` to `VerificationKey::new(scheme, public)`. Constructors validate the components and own the resulting keys. To read a key document, use [rattle_keys](../keys/README.md) and pass `pem.private_key()?` or `pem.public_key()?`. Keep the PEM alive until the constructor returns. Hold on to the validated key to amortize import checks.

RSA uses shortest unsigned big-endian integers, a 2048–8192 bit modulus and an odd public exponent from 3 through 8,589,934,591 (2³³ − 1). Private keys carry all [PKCS #1 two-prime CRT components](https://www.rfc-editor.org/rfc/rfc8017.html#section-3.2). EC scalars use the coordinate width. A supplied public point must match the scalar. Compressed and uncompressed SEC 1 inputs normalize to uncompressed points in `components()`.

## Implementation and checks

The Rattle bindings call [Verified Garbage](https://verified-garbage.dev/) assembly for SHA-2, RSA and ECDSA. ECDSA uses deterministic nonces per [RFC 6979](https://www.rfc-editor.org/rfc/rfc6979.html). PSS signing draws a fresh digest-length salt from the operating system.

RSA import checks the supplied CRT values for consistency with the modulus, public exponent and private exponent. The [upstream key check](https://github.com/pyca/verified-garbage/blob/5e994175760f86828b6b6b503ad7bd97ba4969dc/src/rsa/privatekey.rs#L140-L160) does not separately prove primality of the two factors. Each private RSA operation verifies its result against the public exponent before releasing the signature.

Run `bazelisk test //lib/cryptography/signature:all //lib/jwt:all`. Tests cover the three RFC 6979 vectors for the matching hash widths, fixed-size signatures, malformed points, key pairing and independent two-way interoperability through the [JWT suite](../../jwt/guide.md).

## Caveats / Unsupported

- Linux x86-64-v3, matching the underlying assembly. The upstream proofs apply to particular assembly routines. They do not cover Rattle wrappers, the FFI, key format parsing, the signature protocol or application behavior.
- Signing accepts two-prime RSA and the three named curves above. Only P-256 has a key generator here. There is no private key export, encrypted key loading, DER signature codec or prehashed signing API.
- The private key objects wipe the secret storage they own when dropped. Callers own their original input and copies. No guarantee covers erasure of all temporary copies or page locking.
- Callers select the scheme and provision trusted keys. Public components alone do not establish an identity, certificate chain or key provenance.
