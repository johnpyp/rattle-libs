# rattle_jwt

Sign and verify compact JWTs in Rattle. A signing key and a verification key have distinct types. Each is bound to the one algorithm the application chose when loading it. Verification returns a JSON object only after the signature and registered claims pass.

Add `"//lib/jwt:rattle_jwt"`, `"//lib/json:rattle_json"` and `"@rattle//library/std"` to the target's `deps`. A hosted binary also sets `cc_deps = []`. The [signature library](../cryptography/signature/README.md) uses the pinned Verified Garbage assembly on Linux x86-64-v3. JWT needs no system cryptography library.

## Try a complete exchange

This local example issues a short-lived token, verifies it with the public
key and checks the exact expiration boundary. The fixed clock keeps the
example reproducible. A deployed verifier uses `verify` or a trusted clock
and a separately provisioned public key.

```rattle
#![dialect(Rust)]

use rattle_json::json;
use rattle_jwt::{Algorithm, Error, SigningKey, Validation, VerificationKey};

fn main() -> Result<(), Error> {
    let signing = SigningKey::generate_p256()?;
    let public = VerificationKey::from_jwk(Algorithm::ES256, &signing.public_jwk()?)?;
    let policy = Validation::new("https://issuer.example", "urn:orders");
    let token = signing.sign(&json!({
        "iss": "https://issuer.example", "aud": "urn:orders",
        "sub": "operator-17", "iat": 1000, "exp": 1300,
    }))?;
    let claims = public.verify_at(&token, &policy, 1299)?;
    assert_eq!(claims.get("sub").as_str(), Some("operator-17"));
    assert_eq!(public.verify_at(&token, &policy, 1300), Err(Error::Expired));
    Ok(())
}
```

## Verify a token

Configure the expected issuer, audience, algorithm and trusted public key together. Load the key once for repeated use. A token cannot supply its own key or direct the verifier to a URL. See the [algorithm binding and issuer checks in RFC 8725](https://www.rfc-editor.org/rfc/rfc8725.html#section-3).

```rattle
#![dialect(Rust)]

use rattle_json::Json;
use rattle_jwt::{Algorithm, Error, Validation, VerificationKey};

fn load_key(public_pem: &str) -> Result<VerificationKey, Error> {
    VerificationKey::from_pem(Algorithm::ES256, public_pem)
}

fn read_token(key: &VerificationKey, token: &str) -> Result<Json, Error> {
    let policy = Validation::new("https://issuer.example", "urn:orders");
    key.verify(token, &policy)
}
```

For a single public JSON Web Key, use `VerificationKey::from_jwk(Algorithm::ES256, &jwk)` with a trusted `rattle_json::Json` object. Both single-key constructors pin that key regardless of any token `kid`.

## Verify during key rotation

A service can load the current and previous public keys together from its issuer's [JSON Web Key Set](https://www.rfc-editor.org/rfc/rfc7517.html#section-5). This example accepts an issuer document as bytes. It fixes the signature algorithm and limits the size of the input before loading keys.

```rattle
#![dialect(Rust)]

use rattle_json::{Json, Limits};
use rattle_jwt::{Algorithm, Error, Validation, VerificationKeySet};

fn load_keys(document: &[u8]) -> Result<VerificationKeySet, Error> {
    let limits = Limits { max_bytes: 256 * 1024, max_depth: 8, max_values: 4096 };
    let jwks = limits.parse_bytes(document).map_err(|_| Error::InvalidKey)?;
    VerificationKeySet::from_jwks(Algorithm::RS256, &jwks)
}

fn read_access_token(keys: &VerificationKeySet, token: &str) -> Result<Json, Error> {
    let policy = Validation::new("https://issuer.example", "urn:orders").with_type("at+jwt");
    keys.verify(token, &policy)
}
```

Use a separate set for each issuer. The application obtains the document from a trusted source and replaces the snapshot when keys change. The verifier uses the protected `kid` only for an exact lookup in that snapshot. It never fetches keys, follows certificate links or tries every key on a miss.

### Require application claims

This example uses an [explicit token type](https://www.rfc-editor.org/rfc/rfc8725.html#section-3.11)
and projects verified JSON into a record with a required subject and
space-delimited scope. A malformed profile is an error. A valid token with
a different scope produces `Ok(None)` here.

```rattle
use rattle_json::{Deserialize, from_value};
use rattle_jwt::{Error, Validation, VerificationKeySet};

#[derive(Deserialize)]
struct Access {
    sub: String,
    scope: String,
}

fn order_reader(keys: &VerificationKeySet, token: &str) -> Result<Option<String>, Error> {
    let policy = Validation::new("https://issuer.example", "urn:orders").with_type("at+jwt");
    let claims = keys.verify(token, &policy)?;
    let access: Access = from_value(&claims).map_err(|_| Error::InvalidClaims)?;
    if access.sub.is_empty() {
        return Err(Error::InvalidClaims);
    }
    Ok(access.scope.split(' ').any(|item| item == "orders:read").then_some(access.sub))
}
```

The service still decides which orders this subject may read. Keep the
trusted key set and validation policy under the service's control.

## Validation policy

Both verification APIs enforce a strict [JWT claims](https://www.rfc-editor.org/rfc/rfc7519.html#section-4.1) profile.

| Field | Rule |
| --- | --- |
| `alg` | Exact match with the key's configured algorithm |
| `typ` | Required and exactly `JWT` by default. Use `.with_type("at+jwt")` for another explicit type |
| `iss` | Exact match with the nonempty expected issuer |
| `aud` | Exact match with the nonempty expected audience, or an array of strings containing it |
| `exp` | Required. The current time must be strictly earlier |
| `nbf`, `iat` | If present, neither may be in the future |
| `sub`, `jti` | If present, each must be a string |

Dates use nonnegative whole Unix seconds with no clock tolerance. `verify_at(token, &policy, seconds)` takes time from a trusted application clock. Applications remain responsible for authorization, replay prevention and any profile-specific requirements, including expected subject or scope.

## Issue a token

```rattle
#![dialect(Rust)]

use rattle_json::json;
use rattle_jwt::{Algorithm, Error, SigningKey};

fn issue(private_pem: &str, now: u64) -> Result<String, Error> {
    let key = SigningKey::from_pem(Algorithm::ES256, private_pem)?;
    let expires = now.checked_add(300).ok_or(Error::Clock)?;
    key.sign(&json!({
        "iss": "https://issuer.example",
        "aud": "urn:orders",
        "sub": "operator-17",
        "iat": now,
        "exp": expires,
    }))
}
```

`sign` sets `typ` to `JWT` and `alg` to the key's algorithm. `sign_with_header(&header, &claims)` accepts a custom protected header with a nonempty `typ` and matching `alg`. For a rotating ES256 key, use a header such as `{"alg":"ES256","typ":"JWT","kid":"orders-2"}` and publish the same `kid` on the corresponding public JWK. Signing accepts any bounded claims object so issuers can supply the fields their applications require.

`SigningKey::generate_p256()` creates an ephemeral ES256 key. `key.public_jwk()` exports [public JWK members](https://www.rfc-editor.org/rfc/rfc7518.html#section-6) for any supported key. The signing handle owns its private key and exports only public components. Callers retain responsibility for their input PEM buffers. The signature provides integrity. Anyone who receives a compact JWT can decode its header and claims. Keep secrets out of both, and avoid logging tokens.

## Caveats / Unsupported

- Only signed compact JWTs using RS256/384/512, PS256/384/512 or ES256/384/512 are supported. There is no HMAC, EdDSA, unsigned token or JWE support. Headers containing `crit` or `b64` are rejected.
- Signing accepts one unencrypted two-prime RSA or named-curve EC private key in PEM format, or a generated P-256 key. RSA keys require a 2048–8192 bit modulus and an odd public exponent from 3 through 2³³ − 1. JWK and JWK Set imports are for public verification keys only. The application handles key retrieval and refresh.
- Verification accepts compact tokens up to 64 KiB. Signing and verification limit the decoded header to 4 KiB and claims to 32 KiB. See [key formats and bounds](guide.md) for nesting, key size and key set limits.
