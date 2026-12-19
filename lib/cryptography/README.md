# rattle_cryptography

```rattle
#![dialect(Rust)]

use rattle_cryptography::sha2::Sha256;

const EMPTY: Sha256 = Sha256::new();

fn main() {
    let mut hash = EMPTY;
    hash.update(b"a");
    hash.update(b"bc");
    assert_eq!(hash.clone().finalize(), Sha256::digest(b"abc"));
    assert_eq!(hash.finalize_hex(), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
}
```

Add `//lib/cryptography:rattle_cryptography` and `@rattle//library/std` to `deps`. Set `cc_deps = []` and `proved = False` on the binary or test, and `const_eval = True` when using constant initializers. Import `rattle_cryptography::Digest` for `Sha256::digest_hex(data)`, `Sha256::digest_reader(reader)?`, `Sha256::digest_reader_hex(reader)?` and `hash.update_reader(reader)?`.

For [PEM and DER key formats](keys/README.md), depend on `rattle_keys` separately.
It reads RSA and named-curve EC components without linking a signing backend.
Use [rattle_crypto_signature](signature/README.md) when you want to sign or
verify messages with those keys. It uses the same pinned assembly as the
standalone RSA and ECDSA libraries.

## Choose a library

See the [standalone examples](#standalone-family-examples) for one consumer per native library and the [BLAKE3 guide](blake3/README.md) for the portable implementation.

The [umbrella](src/lib.rt) re-exports the algorithm families and their shared types. Use `rattle_cryptography::sha2::Sha256` and `rattle_cryptography::aead::AesGcm` together, or depend on just `//lib/cryptography:rattle_crypto_sha2` and import `rattle_crypto_sha2::Sha256` as in the [standalone example](examples/sha256.rt). Both paths name the same type. A native family links only its own assembly and the common routines.

| Import under `rattle_cryptography` | Standalone target under `//lib/cryptography:` | Public API | Example |
| --- | --- | --- | --- |
| root | [`rattle_crypto_core`](core/lib.rt) | `Digest`, `CryptographicDigest`, `Secret<N>`, `constant_time_eq`, `wipe`, `wipe_words` | [Secret storage](#manage-short-lived-secret-storage) |
| `sha2` | [`rattle_crypto_sha2`](sha2/lib.rt) | SHA-224/256/384/512, SHA-512/224 and SHA-512/256. HMAC and HKDF over SHA-256/384/512. | [HMAC and HKDF](#verify-hmac-and-expand-a-key) |
| `aead` | [`rattle_crypto_aead`](aead/lib.rt) | `Aead` for `AesGcm`, `ChaCha20Poly1305`, `AesCcm` and `AesGcmSiv` | [Detached tag](#keep-a-detached-aes-gcm-tag) |
| `curve25519` | [`rattle_crypto_curve25519`](curve25519/lib.rt) | `x25519::PrivateKey` for exchange, `ed25519::{SigningKey, VerifyingKey}` for signatures | [Ed25519](#sign-and-verify-with-ed25519) |
| `curve448` | [`rattle_crypto_curve448`](curve448/lib.rt) | `x448::PrivateKey` and `ed448::{SigningKey, VerifyingKey}`. Ed448 contexts are 0–255 bytes. | [X448](#exchange-public-keys-with-x448) |
| `ecdsa` | [`rattle_crypto_ecdsa`](ecdsa/lib.rt) | [Deterministic signing, verification and ECDH](ecdsa/README.md) for `p256`, `p384` and `p521` | [P-256 and DER](#verify-a-p-256-signature) |
| `rsa` | [`rattle_crypto_rsa`](rsa/lib.rt) | RSASSA-PSS and PKCS#1 v1.5 signing and verification over SHA-256/384/512 digests | [PSS](#verify-an-rsa-pss-signature) |
| `hashes` | [`rattle_crypto_hashes`](hashes/lib.rt) | SHA-3, SHAKE128/256 readers and sequential `Blake2b<N>` and `Blake2s<N>` with optional keys | [Digest widths](#choose-fixed-or-extendable-output) |
| `blake3` | [`//lib/cryptography/blake3:rattle_blake3`](blake3/src/lib.rt) | Portable BLAKE3 `Hasher`, keyed mode, key derivation and extendable output | [Keyed and XOF](blake3/README.md) |
| `password` | [`rattle_crypto_password`](password/lib.rt) | `PasswordKdf` for `Argon2` v1.3, `Scrypt` and HMAC-SHA-2 `Pbkdf2` | [scrypt](#check-an-scrypt-implementation-against-a-published-vector) |
| `mlkem` | [`rattle_crypto_mlkem`](mlkem/lib.rt) | `mlkem768` and `mlkem1024` encapsulation and decapsulation keys | [Encapsulation](#exchange-an-ml-kem-ciphertext) |
| `mldsa` | [`rattle_crypto_mldsa`](mldsa/lib.rt) | `mldsa44`, `mldsa65` and `mldsa87` pure ML-DSA signing and verification with 0–255 byte contexts | [Signing context](#give-a-signature-an-application-context) |

## Stream a digest

SHA-2, SHA-3, BLAKE2 and BLAKE3 implement the same [digest traits](../digest/core/README.md). Require a specific output type when a protocol fixes the width. The [digest library](../digest/README.md) also provides generic consumers and non-cryptographic checksums.

```rattle
#![dialect(Rust)]

use rattle_cryptography::{CryptographicDigest, blake3::Hasher, hashes::Sha3_256};
use std::io::{self, Read};

fn id<D: CryptographicDigest<Output = [u8; 32]>>(input: impl Read) -> io::Result<[u8; 32]> {
    D::digest_reader(input)
}

fn main() -> io::Result<()> {
    let input = &b"abc"[..];
    assert_eq!(id::<Sha3_256>(input)?, Sha3_256::digest(input));
    assert_eq!(id::<Hasher>(input)?, Hasher::digest(input));
    Ok(())
}
```

## Authenticate a record

This [example](examples/records.rt) uses the umbrella target. Every encryption under a given key needs a unique 12-byte nonce. The receiver must supply the same nonce and associated data. `seal` appends a 16-byte tag and `open` returns plaintext only after authenticating it.

```rattle
#![dialect(Rust)]

use rattle_cryptography::{Secret, aead::{Aead, AesGcm}};

fn main() -> Result<(), String> {
    let key = Secret::<32>::random().map_err(|e| e.to_string())?;
    let cipher = AesGcm::new(key.as_bytes()).map_err(|e| e.to_string())?;
    let nonce = [0; 12]; // First and only record encrypted with this fresh key.
    let packet = cipher.seal(&nonce, b"record", b"hello").map_err(|e| e.to_string())?;
    let plain = cipher.open(&nonce, b"record", &packet).map_err(|e| e.to_string())?;
    assert_eq!(plain, b"hello");
    assert!(cipher.open(&nonce, b"other", &packet).is_err());
    Ok(())
}
```

For caller-owned storage, use `encrypt_in_place` and `decrypt_in_place` with a separate tag. A tag mismatch clears the mutable buffer. `check_lengths` checks limits before allocation. AES-GCM and CCM accept 16, 24 or 32 key bytes, GCM-SIV accepts 16 or 32, and ChaCha20-Poly1305 requires 32.

## Standalone family examples

Each library below is a public Bazel target named after its import.
For example, use `//lib/cryptography:rattle_crypto_sha2` and
`//lib/cryptography:rattle_crypto_core` together when importing both.
Examples that format arbitrary bytes with `hex::encode` also use
[`//lib/encoding/hex:rattle_hex`](../encoding/hex/README.md).
Keep `@rattle//library/std`, `cc_deps = []` and `proved = False` on the
hosted executable. The private vector reader, linked-code fixtures, TLS
replay and OpenSSL test provider are test infrastructure. A consumer
needs none of them.

**All fixed keys, salts, messages, nonces and expected values in these
examples are public test data.** Keep production keys out of source code,
command-line arguments and diagnostic output.

### Manage short-lived secret storage

`Secret<N>` owns a fixed-size buffer. Borrow its bytes when calling another
primitive. If an external API requires a mutable scratch copy, explicitly
wipe that copy after use. Lengths passed to `constant_time_eq` are public.

```rattle
#![dialect(Rust)]
use rattle_crypto_core::{Secret, constant_time_eq, wipe};
use std::io;

fn main() -> io::Result<()> {
    let key = Secret::<32>::random()?;
    let mut scratch = [0u8; 32];
    scratch.copy_from_slice(key.as_bytes());
    let same = constant_time_eq(key.as_bytes(), &scratch);
    wipe(&mut scratch);
    assert!(same);
    assert_eq!(scratch, [0; 32]);
    Ok(())
}
```

### Verify HMAC and expand a key

These are the first SHA-256 cases from
[RFC 4231](https://www.rfc-editor.org/rfc/rfc4231.html#section-4.2) and
[RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html#appendix-A.1).
Check a received tag with `verify`. Hex encoding here is only for comparison
to the published vectors.

```rattle
#![dialect(Rust)]
use rattle_hex as hex;
use rattle_crypto_sha2::{HkdfSha256, HmacSha256, OutputTooLong};

fn main() -> Result<(), OutputTooLong> {
    let key = [0x0b; 20];
    let tag = HmacSha256::mac(&key, b"Hi There");
    assert_eq!(hex::encode(&tag),
        "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7");
    let mut check = HmacSha256::new(&key);
    check.update(b"Hi ");
    check.update(b"There");
    assert!(check.verify(&tag));

    let salt: Vec<u8> = (0..13).collect();
    let info: Vec<u8> = (240..250).collect();
    let hkdf = HkdfSha256::new(&salt, &[0x0b; 22]);
    let output = hkdf.expand_key::<42>(&info)?;
    assert_eq!(hex::encode(output.as_bytes()),
        "3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf34007208d5b887185865");
    Ok(())
}
```

### Choose fixed or extendable output

The [hashes library](hashes/lib.rt) includes SHA-3, BLAKE2 and SHAKE.
BLAKE2's output size is measured in bytes and participates in initialization.
SHAKE instead fills the destination you supply. For reader-based hashing,
import the re-exported `Digest` trait.

```rattle
#![dialect(Rust)]
use rattle_hex as hex;
use rattle_crypto_hashes::{Blake2b, Digest, Sha3_256, Shake128};
use std::io;

fn main() -> io::Result<()> {
    assert_eq!(Sha3_256::digest_reader_hex(&b"abc"[..])?,
        "3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532");
    assert_eq!(Blake2b::<32>::digest_hex(b"abc"),
        "bddd813c634239723171ef3fee98579b94964e3bb1cb3e427262c8c068d52319");
    let mut output = [0; 16];
    Shake128::digest(b"", &mut output);
    assert_eq!(hex::encode(&output), "7f9c2ba4e88f827d616045507605853e");
    Ok(())
}
```

### Keep a detached AES-GCM tag

This [NIST GCM fixture](aead/gcm.txt) has a 128-bit key, a 96-bit nonce
and empty associated data. The application owns the ciphertext buffer and
the tag separately. Follow the protocol's
[nonce requirements](https://www.rfc-editor.org/rfc/rfc5116.html#section-3.1)
for real records. Use a decrypted buffer only after successful verification.

```rattle
#![dialect(Rust)]
use rattle_crypto_aead::{Aead, AesGcm, Error};
use rattle_hex as hex;

fn main() -> Result<(), Error> {
    let key = b"\x7f\xdd\xb5\x74\x53\xc2\x41\xd0\x3e\xfb\xed\x3a\xc4\x4e\x37\x1c";
    let nonce = b"\xee\x28\x3a\x3f\xc7\x55\x75\xe3\x3e\xfd\x48\x87";
    let message = b"\xd5\xde\x42\xb4\x61\x64\x6c\x25\x5c\x87\xbd\x29\x62\xd3\xb9\xa2";
    let cipher = AesGcm::new(key)?;
    let mut data = *message;
    let tag = cipher.encrypt_in_place(nonce, b"", &mut data)?;
    assert_eq!(hex::encode(&data), "2ccda4a5415cb91e135c2a0f78c9b2fd");
    assert_eq!(hex::encode(&tag), "b36d1df9b9d5e596f83e8b7f52971cb3");
    cipher.decrypt_in_place(nonce, b"", &mut data, &tag)?;
    assert_eq!(&data, message);
    Ok(())
}
```

### Sign and verify with Ed25519

The [first Ed25519 example in RFC 8032](https://www.rfc-editor.org/rfc/rfc8032.html#section-7.1)
signs an empty message. The receiver uses only the public encoding.
For new keys use `SigningKey::generate()?`.

```rattle
#![dialect(Rust)]
use rattle_hex as hex;
use rattle_crypto_curve25519::ed25519::{SigningKey, VerifyingKey};

fn main() {
    let seed = [
        0x9d, 0x61, 0xb1, 0x9d, 0xef, 0xfd, 0x5a, 0x60,
        0xba, 0x84, 0x4a, 0xf4, 0x92, 0xec, 0x2c, 0xc4,
        0x44, 0x49, 0xc5, 0x69, 0x7b, 0x32, 0x69, 0x19,
        0x70, 0x3b, 0xac, 0x03, 0x1c, 0xae, 0x7f, 0x60,
    ];
    let signing = SigningKey::from_seed(&seed);
    let signature = signing.sign(b"");
    let public = *signing.verifying_key().as_bytes();
    assert_eq!(hex::encode(&public),
        "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a");
    let verifier = VerifyingKey::from_bytes(&public);
    assert!(verifier.verify(b"", &signature));
    assert!(!verifier.verify(b"changed", &signature));
}
```

### Exchange public keys with X448

This local round trip exercises both sides of the
[RFC 7748](https://www.rfc-editor.org/rfc/rfc7748.html#section-6)
exchange. Check for a rejected peer before using an output. In an application,
authenticate the peer independently and pass the result into the protocol's
key derivation step. The X25519 API has the same shape with 32-byte keys.

```rattle
#![dialect(Rust)]
use rattle_crypto_core::constant_time_eq;
use rattle_crypto_curve448::x448::PrivateKey;

fn main() -> Result<(), String> {
    let alice = PrivateKey::generate().map_err(|e| e.to_string())?;
    let bob = PrivateKey::generate().map_err(|e| e.to_string())?;
    let a = alice.exchange(&bob.public_key()).ok_or("Invalid peer.")?;
    let b = bob.exchange(&alice.public_key()).ok_or("Invalid peer.")?;
    assert!(constant_time_eq(a.as_bytes(), b.as_bytes()));
    Ok(())
}
```

### Verify a P-256 signature

These two verification programs consume local binary fixtures. Supply the
trusted public key and the digest you computed over the intended message.
The first expects an uncompressed SEC 1 point, a SHA-256 digest and a DER
signature. The [P-256 vectors](ecdsa/p256_verify.txt) store each as hex in
fields one, two and four. Decode a row ending in `P` to run a positive case.

```rattle
#![dialect(Rust)]
use rattle_crypto_ecdsa::p256;
use std::fs;

fn main() -> Result<(), String> {
    let point = fs::read("public.sec1").map_err(|e| e.to_string())?;
    let hash = fs::read("digest.bin").map_err(|e| e.to_string())?;
    let signature = fs::read("signature.der").map_err(|e| e.to_string())?;
    let key: &p256::Point = point.as_slice().try_into().map_err(|_| "Expected 65 key bytes.")?;
    let digest: &[u8; 32] = hash.as_slice().try_into().map_err(|_| "Expected SHA-256.")?;
    if !p256::verify_der(key, digest, &signature) {
        return Err("Signature rejected.".into());
    }
    Ok(())
}
```

For fixed-width `r || s`, call `p256::verify_digest` with a 64-byte
signature. The P-384 API uses a 97-byte point, a SHA-384 digest and 96 bytes
for the fixed-width form. P-521 pairs a 133-byte point with SHA-512 and
a 132-byte signature. Use `normalize_point` to validate and expand a
compressed SEC 1 key before verification.

### Sign a message

`sign` hashes the message with the curve's matching hash. If you already
have the digest, use `sign_digest`. The same API works for all three curves.

```rattle
#![dialect(Rust)]
use rattle_crypto_ecdsa::p521;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let key = p521::PrivateKey::generate()?;
    let signature = key.sign(b"hello")?;
    let point = key.public_key();
    assert!(p521::verify(point, b"hello", &signature));
    assert!(!p521::verify(point, b"changed", &signature));
    Ok(())
}
```

### Verify an RSA-PSS signature

Use unsigned big-endian public components. The first
[RSA-PSS vector](rsa/pss.txt) supplies the modulus, exponent, digest and
signature in that order as hex fields. Decode them into the four files
below. Its salt length is 32 bytes. A second SHA-256 vector uses a different
salt length and should fail this particular check. The
[PSS](https://www.rfc-editor.org/rfc/rfc8017.html#section-8.1) method
shown here uses the digest length for the salt. If a protocol fixes a
different length, call `verify_pss_with_salt_len`.

```rattle
#![dialect(Rust)]
use rattle_crypto_rsa::{Digest, PublicKey};
use std::fs;

fn main() -> Result<(), String> {
    let n = fs::read("modulus.bin").map_err(|e| e.to_string())?;
    let e = fs::read("exponent.bin").map_err(|e| e.to_string())?;
    let key = PublicKey::new(&n, &e).map_err(|e| e.to_string())?;
    let hash = fs::read("digest.bin").map_err(|e| e.to_string())?;
    let signature = fs::read("signature.bin").map_err(|e| e.to_string())?;
    let digest = hash.as_slice().try_into().map_err(|_| "Expected SHA-256.")?;
    if !key.verify_pss(Digest::Sha256(digest), &signature) {
        return Err("Signature rejected.".into());
    }
    Ok(())
}
```

The key constructor checks the representation. Apply your application's
key-size policy separately using `key.modulus_bits()`. Choose the signature
scheme before verification. The RSA `Digest` enum carries precomputed bytes,
distinct from the shared streaming `Digest` trait.

For signing, `PrivateKey::from_crt(n, e, d, p, q, dp, dq, qinv)` checks
the eight two-prime components. `key.sign_pss(digest)?` draws a fresh
digest-length salt. `key.sign_pkcs1v15(digest)?` is deterministic.
See [signing with encoded keys](signature/README.md) for the message API.

### Check an scrypt implementation against a published vector

[RFC 7914](https://www.rfc-editor.org/rfc/rfc7914.html#section-12) starts
with empty inputs and small costs for testing only. This example checks
the first 32 bytes of its output. The byte budget includes scratch storage.
A deployment needs its own approved cost policy and a fresh salt for each
credential.

```rattle
#![dialect(Rust)]
use rattle_hex as hex;
use rattle_crypto_password::{Error, PasswordKdf, Scrypt};

fn main() -> Result<(), Error> {
    let fixture = Scrypt { n: 16, r: 1, p: 1, max_memory: 8192 };
    let kdf: &dyn PasswordKdf = &fixture;
    let key = kdf.derive_key::<32>(b"", b"")?;
    assert_eq!(hex::encode(key.as_bytes()),
        "77d6576238657b203b19ca42c18a0497f16b4844e3074ae8dfdffa3fede21442");
    Ok(())
}
```

### Exchange an ML-KEM ciphertext

This [ML-KEM-768](https://csrc.nist.gov/pubs/fips/203/final) round trip
reimports the encoded public key on the sender's side. Only the ciphertext
travels back. The comparison is a local test of both sides, never a step
that sends either secret to the other party.

```rattle
#![dialect(Rust)]
use rattle_crypto_core::constant_time_eq;
use rattle_crypto_mlkem::{Error, mlkem768::{DecapsulationKey, EncapsulationKey}};

fn main() -> Result<(), Error> {
    let receiver = DecapsulationKey::generate()?;
    let encoded = receiver.encapsulation_key().as_bytes();
    let peer = EncapsulationKey::from_bytes(encoded)?;
    let (sent, ciphertext) = peer.encapsulate()?;
    let received = receiver.decapsulate(&ciphertext)?;
    assert!(constant_time_eq(sent.as_bytes(), received.as_bytes()));
    Ok(())
}
```

### Give a signature an application context

Pure [ML-DSA](https://csrc.nist.gov/pubs/fips/204/final) accepts the
original message and a separate context. The two sides must agree on both.
Here a signature intended for a release manifest is rejected for a second
purpose even when the message bytes are identical.

```rattle
#![dialect(Rust)]
use rattle_crypto_mldsa::{Error, mldsa65::{SigningKey, VerifyingKey}};

fn main() -> Result<(), Error> {
    let signing = SigningKey::generate()?;
    let verifier = VerifyingKey::from_bytes(signing.verifying_key().as_bytes());
    let manifest = b"package=example\nversion=1\n";
    let signature = signing.sign(manifest, b"release/v1")?;
    assert!(verifier.verify(manifest, b"release/v1", &signature));
    assert!(!verifier.verify(manifest, b"archive/v1", &signature));
    Ok(())
}
```

## Keys and input limits

- Use `generate` to create private keys. Randomness comes from Linux `getrandom`. Import seeds only from a suitable random generator or protected key storage. Keep agreement and signing keys separate. Feed agreement outputs into the protocol's KDF and authenticate the peer independently.
- `HmacSha256::verify` checks the full tag. `HkdfSha256::new(salt, ikm)` extracts once and can expand repeatedly, limited to 255 digest blocks per expansion. Use `expand_key::<32>(info)` to obtain a `Secret<32>`. SHA-384 and SHA-512 follow the same API.
- A `&dyn PasswordKdf` supports `derive_key::<32>(password, salt)` and `verify` with a fixed-length stored value of at least 16 bytes. Choose a fresh salt for each credential and enforce a local cost policy before derivation. Argon2 and scrypt require a caller-supplied heap budget in bytes, including scratch. Argon2's `memory_kib` is a separate algorithm parameter. Lanes run serially.
- SHA-224 and SHA-256 accept fewer than 2⁶⁴ bits. SHA-512-family streams use a 64-bit byte counter. An overlong `Write` returns `InvalidInput` before consuming the data. Infallible `update` methods panic at their limits. BLAKE2 digest sizes must be 1–64 bytes for BLAKE2b and 1–32 for BLAKE2s. Read a bounded amount from SHAKE streams.
- ML-KEM decapsulation follows implicit rejection. Receiving a key does not authenticate a ciphertext. ML-DSA `sign` uses fresh randomness and `sign_deterministic` selects the deterministic variant. Both families accept private seeds and keep the expanded keys private.

Run `bazelisk test //lib/cryptography/...` for the [known-answer, interoperability and linked-code tests](tests/README.md). Run `bazelisk run //lib/cryptography:records_example` for the AEAD example.

The [assembly provenance and licenses](vendor/README.md) cover the imported
Verified Garbage routines. The [BLAKE3 port](blake3/PROVENANCE.md) has
separate provenance, license choices and verification boundaries.

## Caveats / Unsupported

- The umbrella and native targets require hosted Linux x86-64-v3. CPUID must be available and all CPUs used by the process must support the selected extensions. Some routines set MXCSR status flags and assert that the control bits have their default values. See [CPU and ABI requirements](vendor/README.md#cpu-and-abi). The standalone BLAKE3 target uses Rattle alone.
- Only the listed subset of Verified Garbage is exposed. AEAD requires a 12-byte nonce and a full 16-byte tag.
- RSA accepts odd public exponents from 3 through 2³³ − 1. The primitive accepts 512–8192-bit moduli for compatibility with test vectors. The signature and JWT APIs require at least 2048 bits. Private key import checks CRT consistency and does not test primality.
- Callers own nonce tracking, key policy and peer authentication. The [key reader](keys/README.md) handles individual PEM and DER keys. There is no X.509 validation, password string format, hybrid KEM negotiation or TLS transport. The [OpenSSL provider](TLS.md#private-openssl-callback-test) is a private SHA-256 test fixture.
- The [upstream Lean proofs](vendor/README.md#proof-boundary) cover assembly under its contracts. The Rattle calls, CPU dispatch and linking are tested separately. The portable BLAKE3 implementation is independent of Verified Garbage. There is no end-to-end proof or certification. Timing guarantees vary by routine.
- The `CryptographicDigest` marker accepts downstream implementations. Callers choose the algorithm and output size for their protocol. BLAKE2 checks the configured width at construction and panics if it falls outside the ranges above. SHAKE output streams never reach EOF.
- `Secret<N>` wipes its current storage on drop. Copies, moves, registers and abrupt termination can leave data elsewhere.
