# JWT key formats and interoperability

[Quick start](README.md)

## Key formats and bounds

| [JWA algorithm](https://www.rfc-editor.org/rfc/rfc7518.html#section-3) | Required key | Signature |
| --- | --- | --- |
| RS256, RS384, RS512 | RSA, 2048–8192 bits | PKCS#1 v1.5 |
| PS256, PS384, PS512 | RSA, 2048–8192 bits | PSS with matching MGF1 digest and digest-length salt |
| ES256, ES384, ES512 | P-256, P-384, P-521 respectively | Fixed-width R followed by S, 64, 96 or 132 bytes total |

Load a single unencrypted PKCS#8, RSA or EC private key for signing. Verification accepts a SubjectPublicKeyInfo `PUBLIC KEY` PEM, a public JWK or a public JWK Set. Input PEM is limited to 128 KiB. `Algorithm` parses exact, case-sensitive names. The library supports signed compact tokens only. It rejects critical header extensions and the `b64` extension.

The parser caps compact input at 64 KiB. The [JSON codec](../json/README.md) requires UTF-8 and rejects duplicate fields. Both signing and verification cap the decoded header at 4 KiB, 8 nesting levels and 128 values, and the claims at 32 KiB, 32 levels and 4,096 values. The [base64url codec](../encoding/README.md) rejects padding and nonzero unused bits. Errors exclude source keys, tokens and claim values.

## Import public JSON keys

Use a trusted source associated with the expected issuer. The application selects one `Algorithm` at import. Key material follows [RFC 7518 section 6](https://www.rfc-editor.org/rfc/rfc7518.html#section-6).

* A public RSA key supplies `kty: "RSA"`, `n` and `e`. Encode the integers as unsigned big-endian bytes with no leading zero.
* A public EC key supplies `kty: "EC"`, `crv`, `x` and `y`. Each coordinate is exactly 32, 48 or 66 bytes for P-256, P-384 or P-521, respectively. Preserve leading zero bytes.
* Use unpadded base64url for the integers and coordinates. Private and symmetric key members are rejected on imported keys. OpenSSL checks the resulting public key before use.
* When present, `alg` must name the configured algorithm, `use` must be `"sig"` and `key_ops` must be `["verify"]`. Certificate fields and URLs supply no trust or key material.

`VerificationKeySet::from_jwks` accepts at most 128 entries in the `keys` array. It skips other key types, curves, algorithms and purposes. Every eligible key must be valid and have a unique nonempty string `kid` of at most 4,096 bytes. At least one eligible key must remain. If loading fails with `Error::InvalidKey`, check the document and configured algorithm.

During set verification, a missing or malformed `kid` produces `Error::InvalidHeader`. An unknown ID produces `Error::InvalidKey`. A known ID with a mismatched signature produces `Error::InvalidSignature`. Keep key refresh under application control and rate limit any refreshes triggered by unknown IDs. For issuers that omit key IDs, configure a single trusted `VerificationKey`.

## Tests

```sh
bazelisk test //lib/jwt:all
```

The Rattle tests load the [public key set in RFC 7517 Appendix A.1](https://www.rfc-editor.org/rfc/rfc7517.html#appendix-A.1) and cover header policy, date boundaries, audience membership, key rotation, ephemeral keys and ECDSA formatting. The [interoperability test](tests/interop.py) generates fresh keys locally with the OpenSSL CLI. It verifies tokens in both directions for every algorithm, imports the same public keys through PEM, JWK and JWK Set, and exercises malformed input, key substitution, invalid PSS parameters and correctly signed invalid claims. It needs no external service.
