# Cryptography test data

Run `bazelisk test //lib/cryptography/...`. The tests compile the native Rattle APIs, call the assembly and check the [linked ELF symbols and code](../vendor/README.md#reproducing-the-assembly). They need no network access or reference implementations at runtime. Every test key and message is public fixture data or generated for that test.

The core, individual families and umbrella each have a linked test. The check fails on extra imports as well as missing ones. The ECDSA group also links the SHA-2 library for the deterministic signing tables.

An additional [private EVP provider test](../TLS.md#private-openssl-callback-test) is tagged `manual`. Only that target links OpenSSL's `libcrypto`. Run it explicitly with `bazelisk test //lib/cryptography/tests/openssl:provider_test`.

## Published cases

The [upstream vector archive](https://github.com/pyca/verified-garbage/tree/5e994175760f86828b6b6b503ad7bd97ba4969dc/vectors) records its sources and archive hashes in [`vectors/sources`](https://github.com/pyca/verified-garbage/tree/5e994175760f86828b6b6b503ad7bd97ba4969dc/vectors/sources). The compact text files here use colon-separated hex fields unless a test names a length or a status explicitly.

| Group | Source and selection |
| --- | --- |
| SHA-256 | [NIST CAVS 11.0](https://csrc.nist.gov/CSRC/media/Projects/Cryptographic-Algorithm-Validation-Program/documents/shs/shabytetestvectors.zip), every SHA256ShortMsg case and the first two SHA256LongMsg cases. Test each two-way split. |
| HMAC and HKDF | [RFC 4231](https://www.rfc-editor.org/rfc/rfc4231.html#section-4.2) and [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html#appendix-A.1) |
| AES-GCM and AES-CCM | NIST [GCM](https://csrc.nist.gov/CSRC/media/Projects/Cryptographic-Algorithm-Validation-Program/documents/mac/gcmtestvectors.zip) `gcmEncryptExtIV` count 0 and [CCM](https://csrc.nist.gov/CSRC/media/Projects/Cryptographic-Algorithm-Validation-Program/documents/mac/ccmtestvectors.zip) `VNT` cases with 96-bit nonces and 128-bit tags, across all three key sizes. 75 GCM and 30 CCM cases. |
| AES-GCM-SIV and ChaCha20-Poly1305 | All 50 cases in [RFC 8452 Appendix C](https://www.rfc-editor.org/rfc/rfc8452.html#appendix-C) and [RFC 8439 §2.8.2](https://www.rfc-editor.org/rfc/rfc8439.html#section-2.8.2) |
| X25519, X448, Ed25519 and Ed448 | [RFC 7748 §6](https://www.rfc-editor.org/rfc/rfc7748.html#section-6) key agreement pairs and the five Ed25519 and nine Ed448 pure-message cases in [RFC 8032 §7](https://www.rfc-editor.org/rfc/rfc8032.html#section-7) |
| ECDH and ECDSA | NIST `KAS_ECC_CDH_PrimitiveTest.txt` and `SigVer.rsp` from the pinned archive. For each of P-256/SHA-256, P-384/SHA-384 and P-521/SHA-512, 25 exchanges and 15 signature checks. Tests round-trip compressed SEC 1 points and verify fixed-width and DER signatures. |
| ECDSA signing | The six `sample` and `test` signatures from [RFC 6979 A.2.5–7](https://www.rfc-editor.org/rfc/rfc6979.html#appendix-A.2.5), one pair for each curve and its matching hash. |
| RSA signing | [Discarded test keys](../rsa/crt.txt) from OpenSSL 4.1.1, including a 2048-bit key, a 512-bit boundary case, the SHA-2 digests of `Rattle RSA signature test` and deterministic 2048-bit PKCS#1 signatures. |
| RSA-PSS | First passing SHA-256, SHA-384 and SHA-512 cases for both 2048- and 3072-bit moduli from NIST CAVS 11.1 `SigVerPSS_186-3.rsp`, with explicit salt lengths from the file header. Only the public components, digest, signature and salt length are retained. |
| BLAKE2 | 48 keyed and unkeyed [reference cases](https://github.com/BLAKE2/BLAKE2/blob/ed1974ea83433eba7b2d95c5dcd9ac33cb847913/testvectors/blake2-kat.json) around block boundaries |
| scrypt and Argon2 | First two [RFC 7914 §12](https://www.rfc-editor.org/rfc/rfc7914.html#section-12) cases and all three [RFC 9106 §5](https://www.rfc-editor.org/rfc/rfc9106.html#section-5) variants including the optional secret and associated data. Costs are test values. |
| ML-KEM | NIST ACVP FIPS 203, 25 key generations, 25 encapsulations and ten public-key checks for each of 768 and 1024 |
| ML-DSA | NIST ACVP FIPS 204, 25 key generations and four pure external verification cases per parameter set. The two shortest messages for each expected outcome were selected. |
| TLS 1.3 | [RFC 8448 §3](https://www.rfc-editor.org/rfc/rfc8448.html#section-3) serialized records and published keys. See the [offline replay](../TLS.md#what-runs-today). |

## Independent fixtures

Python 3.11 `hashlib` and `hmac` supplied SHA-2/SHA-3/SHAKE, keyed BLAKE2, PBKDF2 and HMAC expected outputs. The hash input prefixes use byte `(17*i+13) mod 256`. The tests include digest padding and sponge rate boundaries, incremental writes, partial SHAKE reads and long HMAC keys. The Argon2 rounding case was generated with argon2-cffi.

Python cryptography 51.0.1 supplied independent HKDF, AEAD record outputs, DER serialization, 2048-bit RSA public signatures and ML-KEM decapsulation examples. For each ML-KEM parameter set, the last ACVP key-generation seed was used with one independently encapsulated ciphertext and one all-zero ciphertext exercising implicit rejection. Deterministic ML-DSA signatures use OpenSSL 4.1.1 with the ACVP key-generation seeds, message `message` and context `context`. The Rattle tests also sign and verify with fresh OS randomness.

To keep fixtures small, selected large expected values use a SHA-256 fingerprint. This applies to ML-KEM key encodings and encapsulated ciphertexts, ML-DSA key encodings and deterministic signatures, maximum-length HKDF outputs and the separate AEAD record-size cases. Secret outputs for ML-KEM are compared byte for byte. Only standard key encodings are fingerprinted, excluding any internal cached matrix.

## Caveats / Unsupported

- These are selected interoperability cases. Passing them does not constitute NIST validation or extend the [upstream assembly proofs](../vendor/README.md#proof-boundary) to the Rattle API.
- Optional instruction paths run only on compatible hosts. The linked-code checks need unstripped ELF symbols and GNU binutils.
- The TLS replay uses fixed public test data. The opt-in OpenSSL test exercises one digest in a private context. Neither establishes a network connection or validates certificates.
