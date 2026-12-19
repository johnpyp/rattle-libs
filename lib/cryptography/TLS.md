# Using the primitives with TLS

The existing `rattle_tls` stream continues to use system OpenSSL for the handshake, record layer and certificate verification. Adding cryptography targets to a consumer does not change OpenSSL's implementation or the process's trust settings.

## What runs today

`bazelisk test //lib/cryptography:rfc8448_test` runs the [offline client replay](tests/rfc8448/replay.rt) of the [RFC 8448 §3 one-RTT handshake](https://www.rfc-editor.org/rfc/rfc8448.html#section-3). It uses the public test scalar, X25519 shares, RSA modulus and serialized handshake messages from the RFC. The test checks the shared secret and handshake secret, derives TLS 1.3 traffic keys, authenticates and decrypts the server flight, checks RSA-PSS CertificateVerify and HMAC Finished, and reproduces the client's encrypted Finished. It checks the encrypted ticket's content type and length, application data in both directions and both closure alerts.

The fixture uses fixed message offsets and a known public modulus. Its 1024-bit RSA key serves only this test. The replay performs no socket I/O, certificate path validation, identity check, ticket processing, resumption or general message parsing.

## Private OpenSSL callback test

With the OpenSSL 3 or 4 development library installed, explicitly run `bazelisk test //lib/cryptography/tests/openssl:provider_test`. This opt-in [test](tests/openssl/src/tests.rt) creates a private `OSSL_LIB_CTX` and [registers](https://docs.openssl.org/3.5/man3/OSSL_PROVIDER/) a built-in [digest provider](https://docs.openssl.org/3.5/man7/provider-digest/) for SHA-256. It fetches the method with an explicit provider filter and confirms the selected provider's identity. [EVP](https://docs.openssl.org/3.5/man3/EVP_DigestInit/) calls native Rattle function pointers, which use the public `Sha256` API and the same assembly as other consumers.

The test copies an in-progress digest, finishes two distinct messages and counts update, release and teardown callbacks. It covers a single-threaded digest operation with owned contexts and fixed dispatch tables. No TLS connection is created. There is no public provider API, process-wide registration or change to OpenSSL's default context. The callbacks, lifetimes, OpenSSL and the Rattle wrapper all lie outside the [assembly proofs](vendor/README.md#proof-boundary).

## Coverage for a TLS 1.3 client

[RFC 8446 §9.1](https://www.rfc-editor.org/rfc/rfc8446.html#section-9.1) lists the required and recommended algorithms. The table identifies available building blocks. Only the first suite with X25519 and RSA-PSS is exercised together in the replay.

| Operation | Available implementation |
| --- | --- |
| AES-128-GCM/SHA-256, AES-256-GCM/SHA-384, ChaCha20-Poly1305/SHA-256 | `rattle_crypto_aead` with `rattle_crypto_sha2` |
| Optional AES-128-CCM/SHA-256 | `AesCcm` with a 16-byte tag. CCM_8 is unsupported. |
| Transcript, Finished, key schedule | SHA-256/384, HMAC and HKDF. The TLS engine supplies the transcript, labels and context. |
| Key agreement | X25519, X448, P-256, P-384 and P-521. The NIST curves use uncompressed SEC 1 points on the TLS wire. |
| CertificateVerify | RSA-PSS using the message hash for MGF1 and digest-length salt, DER ECDSA with matching curve and hash, pure Ed25519 and Ed448 |
| Certificate signatures | The above primitives and RSA PKCS#1 v1.5 for certificate verification. A verifier must also interpret the algorithm identifiers, key restrictions and certificate policy. |

The ML-KEM APIs are standalone operations. Hybrid key exchange needs a separately specified named group and matching TLS engine support.

## A future integration

1. **Keep the TLS state machine in a maintained engine.** The current client enters OpenSSL through `SSL_connect`. A concrete route is an [OpenSSL provider](https://docs.openssl.org/3.5/man7/provider/) registered in a dedicated library context. [`SSL_CTX_new_ex`](https://docs.openssl.org/3.5/man3/SSL_CTX_new/) scopes algorithm fetching and property selection to the intended TLS contexts. Start with one operation, compare against the default implementation on local connections and check which provider each operation actually selected. Make any fallback policy explicit.
2. **Implement and test the required ABI.** OpenSSL expects provider dispatch tables, operation contexts and parameter handling. For example, a [cipher provider](https://docs.openssl.org/3.5/man7/provider-cipher/) must support its callers' initialization, IV, associated data, tag and update/final behavior. These APIs currently expose one-shot authenticated records. An adapter needs bounded buffering where required, clear ownership of key and nonce state, and error propagation across the ABI. Before moving beyond the private digest test, cover callback errors, concurrent operation contexts, reentrancy and cleanup on every failure path.
3. **Preserve the client's security and transport policy.** Keep trusted roots and connection-specific CA bundles, DNS and IP identity checks, SNI, ALPN, TLS 1.2 support and higher system minimums. Enforce certificate constraints and key sizes independently of the primitives' input limits. Exercise cancellation, deadlines, partial writes, TLS close notifications and HTTP/2 policy against a local peer. A future TLS 1.3-only client would change existing protocol support.
4. **Test more than the fixture.** Include negotiated signature schemes and curves, fragmentation, invalid records and certificates, HelloRetryRequest, per-direction sequence numbers, key updates and any enabled resumption. The TLS layer must ensure nonce uniqueness and enforce record and key lifetime limits. Preserve the engine's authentication boundary before releasing application data.

The [RFC 8446 key schedule](https://www.rfc-editor.org/rfc/rfc8446.html#section-7.1) and [record layer](https://www.rfc-editor.org/rfc/rfc8446.html#section-5) remain protocol responsibilities. The assembly proof boundary ends at the primitive interfaces.
