# rattle_keys

Read one public or private key from a PEM block or a DER slice. Obtain borrowed components for an RSA or elliptic-curve backend. This example inspects a disposable P-256 public key.

```rattle
#![dialect(Rust)]

use rattle_keys::{Curve, Pem, PublicKey, Result};

const PUBLIC: &str = "-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEPjvg6OZuPrJPX+MYkMCXDGqbE/J/
zLQvxNtCcS4jRAahSi7hb47LapjncRtxZhO5Ii8kd6psCQPsyMlQVzjaUA==
-----END PUBLIC KEY-----";

fn main() -> Result<()> {
    let document = Pem::parse(PUBLIC)?;
    let key = document.public_key()?;
    if let PublicKey::Ec { curve, point } = key {
        assert_eq!(curve, Curve::P256);
        assert_eq!(point[0], 4);
        assert_eq!(point.len(), 1 + 2 * curve.width());
        println!("{} public key", curve.name());
    }
    assert_eq!(PublicKey::from_spki(document.as_der())?, key);
    Ok(())
}
```

Add `//lib/cryptography/keys:rattle_keys` and `@rattle//library/std` to your Bazel dependencies. Use `cc_deps = []` and `proved = False` on the binary or test. The parser uses Rattle, [Base64](../../encoding/base64/README.md) and the [core memory wipe](../README.md#manage-short-lived-secret-storage). Production builds require no OpenSSL library or executable.

## Choose the key role first

`Pem::parse` accepts text or bytes, checks the envelope and owns the decoded DER. Keep that owner alive while using borrowed fields. Call `public_key()` or `private_key()` to enforce the expected role and parse the key. The decoder never guesses a second format after an error.

| PEM label | Method on `Pem` | Direct DER equivalent |
| --- | --- | --- |
| `PUBLIC KEY` | `public_key()` | `PublicKey::from_spki(der)` |
| `PRIVATE KEY` | `private_key()` | `PrivateKey::from_pkcs8(der)` |
| `RSA PRIVATE KEY` | `private_key()` | `PrivateKey::from_pkcs1(der)` |
| `EC PRIVATE KEY` | `private_key()` | `PrivateKey::from_sec1(der)` |

For a bare DER RSA public key use `PublicKey::from_pkcs1(der)`. All direct DER readers borrow the caller’s bytes without allocating.

RSA components follow [PKCS #1](https://www.rfc-editor.org/rfc/rfc8017.html#appendix-A.1) and use shortest unsigned big-endian integers. The private view includes `n`, `e`, `d`, `p`, `q`, `dp`, `dq` and `qi` in that order.

EC private scalars retain all 32, 48 or 66 bytes. A [SEC 1 private key](https://www.rfc-editor.org/rfc/rfc5915.html#section-3) may omit its public point. The reader preserves [point encodings](https://www.rfc-editor.org/rfc/rfc5480.html#section-2.2) including their prefix. Compressed points begin with 02 or 03 and carry one coordinate. Uncompressed points begin with 04 and carry both.

## Inspect a private key without printing it

This example reads a single bounded block only when invoked with `--stdin`. It reserves enough space before reading to avoid reallocating the input. Add `//lib/cryptography:rattle_crypto_core` for the explicit wipe.

```rattle
#![dialect(Rust)]

use rattle_crypto_core::wipe;
use rattle_keys::{MAX_KEY_BYTES, Pem, PrivateKey};
use std::error::Error;
use std::io::{self, Read};

fn read_key(input: impl Read) -> Result<Pem, Box<dyn Error>> {
    let limit = MAX_KEY_BYTES + 1;
    let mut bytes = Vec::with_capacity(limit);
    let read = input.take(limit as u64).read_to_end(&mut bytes);
    let parsed = read.map(|_| Pem::parse(&bytes));
    wipe(&mut bytes);
    Ok(parsed??)
}

fn main() -> Result<(), Box<dyn Error>> {
    if std::env::args().nth(1).as_deref() != Some("--stdin") {
        println!("Pass --stdin to inspect one PEM block.");
        return Ok(());
    }
    let document = read_key(io::stdin())?;
    let family = match document.private_key()? {
        PrivateKey::Rsa(_) => "RSA",
        PrivateKey::Ec { curve, .. } => curve.name(),
    };
    println!("{family} private key");
    Ok(())
}
```

## Caveats / Unsupported

- **Validation.** A successful read establishes structure only. Have the backend check the key size, RSA consistency, EC point membership, scalar range and public/private agreement before use. Bind the algorithm and trust source in the calling application.
- **Input.** The limit is 128 KiB including surrounding whitespace. The [PEM profile](https://www.rfc-editor.org/rfc/rfc7468.html) accepts a single block, LF, CRLF or CR, and ASCII whitespace in the Base64 body. Bundles, certificates, encrypted keys, legacy PEM headers, BER indefinite lengths, non-minimal lengths and trailing data are rejected.
- **Formats.** [PKCS #8](https://www.rfc-editor.org/rfc/rfc5208.html#section-5) accepts version 0 without attributes. RSA support covers two-prime keys and the `rsaEncryption` identifier with NULL parameters. EC support covers named P-256, P-384 and P-521 only. Embedded and outer curve names must agree. Hybrid points, explicit curves and points at infinity are unsupported.
- **Storage.** `Pem` wipes temporary Base64 storage and its decoded buffer on drop. It cannot wipe the original input, copies made by callers or I/O libraries, or storage left by abrupt termination. Keep `as_der()` and private fields out of logs.
- **Platform.** The bundled wipe routine requires hosted Linux x86-64-v3. The readers use checked slices and have no end-to-end proof. Run `bazelisk test //lib/cryptography/keys:all` for the structural tests and [independent interoperability checks](tests/interop.py). Only the latter use the OpenSSL CLI, generating fresh test keys in memory.
