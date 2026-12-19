"""Independent JWS producer and consumer using Python and the OpenSSL CLI."""

import base64
import json
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory


NOW = 1_700_000_000
CLAIMS = {
    "iss": "urn:issuer", "aud": ["urn:other", "urn:service"],
    "iat": NOW - 30, "nbf": NOW, "exp": NOW + 1, "sub": "Zoë",
}
CURVES = {
    "ES256": ("prime256v1", "P-256", 32),
    "ES384": ("secp384r1", "P-384", 48),
    "ES512": ("secp521r1", "P-521", 66),
}


def encode(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def decode(text):
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))


def openssl(*args, data=b""):
    return subprocess.run(
        ["openssl", *args], input=data, capture_output=True, timeout=15, check=True,
    ).stdout


def probe(alg, pem=None, *, error=None, **fields):
    request = json.dumps({"alg": alg, "pem": pem, **fields})
    result = subprocess.run(
        [sys.argv[1]], input=request, text=True, capture_output=True, timeout=10,
    )
    if error is not None:
        assert result.returncode == 1 and result.stderr.strip() == error, (alg, error, result.stderr)
        assert not result.stdout
        return
    assert result.returncode == 0, (alg, result.stderr)
    return json.loads(result.stdout)


def der_length(length):
    return bytes([length]) if length < 128 else bytes([0x81, length])


def der_signature(raw):
    # DER INTEGER is signed. Prepend 00 only if needed to keep it positive.
    def integer(unsigned):
        n = int.from_bytes(unsigned, "big")
        body = n.to_bytes(n.bit_length() // 8 + 1, "big")
        return b"\x02" + der_length(len(body)) + body

    split = len(raw) // 2
    body = integer(raw[:split]) + integer(raw[split:])
    return b"\x30" + der_length(len(body)) + body


def raw_signature(der, width):
    offset = 3 if der[1] == 0x81 else 2
    raw = b""
    for _ in range(2):
        assert der[offset] == 2
        length = der[offset + 1]
        offset += 2
        raw += int.from_bytes(der[offset:offset + length], "big").to_bytes(width, "big")
        offset += length
    assert offset == len(der)
    return raw


def key_pair(root, name, *options):
    private, public = root / (name + ".key"), root / (name + ".pub")
    openssl("genpkey", *options, "-out", private)
    openssl("pkey", "-in", private, "-pubout", "-out", public)
    return private, public


def digest_options(alg, salt="digest", mgf=None):
    digest = "sha" + alg[2:]
    if alg.startswith("PS"):
        return [
            "-" + digest, "-sigopt", "rsa_padding_mode:pss", "-sigopt", "rsa_pss_saltlen:" + salt,
            "-sigopt", "rsa_mgf1_md:" + (mgf or digest),
        ]
    return ["-" + digest]


def issue(alg, private, *, header=None, payload=None, **options):
    # Include whitespace and non-ASCII strings. The signing input must survive
    # byte-for-byte even if the recipient's JSON encoder sorts object members.
    if header is None:
        header = json.dumps({"typ": "JWT", "alg": alg}).encode()
    if payload is None:
        payload = json.dumps(CLAIMS, indent=1, ensure_ascii=False).encode()
    message = encode(header) + "." + encode(payload)
    sig = openssl("dgst", "-sign", private, *digest_options(alg, **options), data=message.encode())
    if alg in CURVES:
        sig = raw_signature(sig, CURVES[alg][2])
    return message + "." + encode(sig)


def check_algorithm(alg, private, public):
    signing_pem, verification_pem = private.read_text(), public.read_text()
    response = probe(alg, signing_pem, claims=CLAIMS)
    token, jwk = response["token"], response["jwk"]
    header, payload, signature = token.split(".")
    assert json.loads(decode(header)) == {"typ": "JWT", "alg": alg}
    assert json.loads(decode(payload)) == CLAIMS
    assert all(encode(decode(s)) == s for s in (header, payload, signature))
    sig = decode(signature)
    spki = openssl("pkey", "-pubin", "-in", public, "-pubout", "-outform", "DER")
    if alg in CURVES:
        _, curve, width = CURVES[alg]
        assert len(sig) == width * 2
        sig = der_signature(sig)
        assert set(jwk) == {"kty", "crv", "x", "y"} and jwk["kty"] == "EC" and jwk["crv"] == curve
        x, y = decode(jwk["x"]), decode(jwk["y"])
        assert len(x) == len(y) == width and spki.endswith(b"\x04" + x + y)
        point = spki[-width * 2:]
        public_jwk = {"kty": "EC", "crv": curve, "x": encode(point[:width]), "y": encode(point[width:])}
    else:
        assert set(jwk) == {"kty", "n", "e"} and jwk["kty"] == "RSA" and jwk["e"] == "AQAB"
        modulus = decode(jwk["n"])
        assert len(modulus) == 256 and spki.endswith(modulus + b"\x02\x03\x01\x00\x01")
        public_jwk = {"kty": "RSA", "n": encode(spki[-261:-5]), "e": "AQAB"}
    assert jwk == public_jwk
    path = private.parent / "signature"
    path.write_bytes(sig)
    openssl("dgst", "-verify", public, "-signature", path, *digest_options(alg),
            data=(header + "." + payload).encode())

    external = issue(alg, private)
    assert probe(alg, verification_pem, token=external) == CLAIMS
    assert probe(alg, jwk=public_jwk, token=external) == CLAIMS
    header = {"alg": alg, "typ": "JWT", "kid": "current"}
    with_id = issue(alg, private, header=json.dumps(header).encode())
    keys = {"keys": [{**public_jwk, "alg": alg, "use": "sig", "kid": "current"}]}
    assert probe(alg, jwks=keys, token=with_id) == CLAIMS
    probe(alg, jwks=keys, token=external, error="InvalidHeader")
    probe(alg, jwks=keys, token=with_id, system_clock=True, error="Expired")
    if alg == "RS256":
        for patch in [
            {"n": encode(b"\0" + modulus)}, {"e": "AAEAAQ"}, {"e": "AA"}, {"e": "Ag"},
            {"n": encode(modulus[:128])}, {"n": "AQAB" * 400}, {"n": jwk["n"] + "="},
            {"d": "AA"}, {"p": "AA"}, {"oth": []}, {"alg": "PS256"}, {"use": "enc"},
        ]:
            probe(alg, jwk={**public_jwk, **patch}, token=external, error="InvalidKey")
    altered = token.replace(payload, encode(b'{"iss":"changed"}'))
    probe(alg, verification_pem, token=altered, error="InvalidSignature")
    probe(alg, verification_pem, token=token + "=", error="Malformed")
    if alg.startswith("PS"):
        other_hash = "sha384" if alg == "PS256" else "sha256"
        for options in ({"salt": "0"}, {"mgf": other_hash}):
            probe(alg, verification_pem, token=issue(alg, private, **options), error="InvalidSignature")


def check_point_encodings(alg, private, public):
    # Exercise optional and compressed public points through the actual PEM
    # reader, then compare normalized JWK coordinates to the original SPKI.
    original = probe(alg, private.read_text(), claims=CLAIMS)["jwk"]
    compact_public = openssl("ec", "-in", private, "-conv_form", "compressed", "-pubout")
    assert probe(alg, compact_public.decode(), token=issue(alg, private)) == CLAIMS
    for options in [("-conv_form", "compressed"), ("-no_public",)]:
        pem = openssl("ec", "-in", private, *options).decode()
        result = probe(alg, pem, claims=CLAIMS)
        assert result["jwk"] == original
        assert probe(alg, public.read_text(), token=result["token"]) == CLAIMS


def check_rsa_components(root, private):
    # qInv is the final INTEGER in a two-prime PKCS #1 private key. Changing
    # just its last byte keeps the framing intact but breaks consistency.
    lines = openssl("pkey", "-in", private, "-traditional").splitlines()
    der = bytearray(base64.b64decode(b"".join(lines[1:-1]), validate=True))
    der[-1] ^= 1
    altered = b"\n".join([lines[0], base64.b64encode(der), lines[-1]]).decode()
    probe("RS256", altered, claims=CLAIMS, error="InvalidKey")

    # All import routes enforce the same odd 33-bit exponent limit. Test
    # both the largest supported odd value and the next odd integer.
    for exponent in (2**33 - 1, 2**33 + 1):
        signing, verification = key_pair(
            root, "e" + str(exponent), "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048",
            "-pkeyopt", "rsa_keygen_pubexp:" + str(exponent),
        )
        modulus = openssl("rsa", "-in", signing, "-modulus", "-noout")
        jwk = {"kty": "RSA", "n": encode(bytes.fromhex(modulus.decode().split("=")[1])),
               "e": encode(exponent.to_bytes(5, "big"))}
        for alg in ("RS256", "PS512"):
            token = issue(alg, signing)
            if exponent >= 2**33:
                probe(alg, verification.read_text(), token=token, error="InvalidKey")
                probe(alg, signing.read_text(), claims=CLAIMS, error="InvalidKey")
                probe(alg, jwk=jwk, token=token, error="InvalidKey")
                probe(alg, jwks={"keys": [{**jwk, "kid": "wide"}]}, token=token, error="InvalidKey")
            else:
                assert probe(alg, verification.read_text(), token=token) == CLAIMS
                result = probe(alg, signing.read_text(), claims=CLAIMS)
                assert result["jwk"] == jwk
                assert probe(alg, jwk=jwk, token=result["token"]) == CLAIMS


def check_validation(private, public):
    alg = "ES256"
    pem = public.read_text()
    wrong_headers = [
        b'{"alg":"ES256","alg":"ES256","typ":"JWT"}',
        b'{"alg":"RS256","typ":"JWT"}',
        b'{"alg":"none","typ":"JWT"}',
        b'{"alg":"ES256","typ":"JWT","b64":false}',
        b'{"alg":"ES256","typ":"JWT","crit":["extra"],"extra":1}',
        b'{"alg":"ES256"}',
        b'{"alg":"ES256","typ":"JWT","kid":"' + b'x' * 4096 + b'"}',
    ]
    for header in wrong_headers:
        probe(alg, pem, token=issue(alg, private, header=header), error="InvalidHeader")

    # Every malformed claims object has a valid signature. This specifically
    # exercises parsing and recipient validation, after signature verification.
    bad_claims = [
        b'null', b'[]', b'\xff', b'{"iss":"urn:issuer","iss":"urn:issuer"}',
        b'{"x":"' + b'a' * 32768 + b'"}',
        b'{"x":' + b'[' * 32 + b']' * 32 + b'}',
        b'{"x":[' + b'1,' * 4096 + b'1]}',
    ]
    for payload in bad_claims:
        probe(alg, pem, token=issue(alg, private, payload=payload), error="InvalidClaims")
    for patch, error in [
        ({"iss": "other"}, "InvalidIssuer"), ({"aud": "unrelated"}, "InvalidAudience"),
        ({"aud": [3, "urn:service"]}, "InvalidAudience"), ({"exp": NOW}, "Expired"),
        ({"exp": str(NOW + 1)}, "InvalidClaims"), ({"exp": NOW + 1.5}, "InvalidClaims"),
        ({"nbf": NOW + 1}, "NotYetValid"), ({"iat": NOW + 1}, "NotYetValid"),
    ]:
        payload = json.dumps({**CLAIMS, **patch}).encode()
        probe(alg, pem, token=issue(alg, private, payload=payload), error=error)

    header = {"alg": alg, "typ": "at+jwt", "kid": "primary"}
    token = probe(alg, private.read_text(), claims=CLAIMS, header=header)["token"]
    assert probe(alg, pem, token=token, type="at+jwt") == CLAIMS
    probe(alg, pem, token=token, error="InvalidHeader")

    valid = issue(alg, private)
    expired = issue(alg, private, payload=b'{"iss":"urn:issuer","aud":"urn:service","exp":1}')
    probe(alg, pem, token=expired, system_clock=True, error="Expired")
    prefix, _, signature = valid.split(".")
    for malformed in ["", ".", "..", valid + ".more", valid + "=", "x" * 65537]:
        probe(alg, pem, token=malformed, error="Malformed")
    # An invalid signature takes precedence over any claims diagnostics.
    probe(alg, pem, token=prefix + ".e30." + signature, error="InvalidSignature")
    short = valid.rsplit(".", 1)[0] + "." + encode(decode(signature)[:-1])
    probe(alg, pem, token=short, error="InvalidSignature")


def check_key_binding(root, rsa, ec):
    weak = key_pair(root, "weak", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:1024")
    for alg, (private, public) in [
        ("RS256", weak), ("ES256", rsa), ("PS256", ec), ("ES384", ec),
    ]:
        probe(alg, private.read_text(), claims=CLAIMS, error="InvalidKey")
        probe(alg, public.read_text(), token="a.b.c", error="InvalidKey")
    private, public = ec
    for alg, (signing_key, public_key) in [("RS256", rsa), ("ES256", ec)]:
        pem = openssl("pkey", "-in", signing_key, "-traditional").decode().replace("\n", "\r\n")
        token = probe(alg, pem, claims=CLAIMS)["token"]
        assert probe(alg, public_key.read_text(), token=token) == CLAIMS
    probe("ES256", private.read_text(), token="a.b.c", error="InvalidKey")
    probe("ES256", public.read_text(), claims=CLAIMS, error="InvalidKey")
    probe("ES256", private.read_text() + public.read_text(), claims=CLAIMS, error="InvalidKey")
    probe("ES256", private.read_text() + "unexpected", claims=CLAIMS, error="InvalidKey")
    probe("ES256", private.read_text() + " " * 131072, claims=CLAIMS, error="InvalidKey")
    probe("ES256", "-----BEGIN ENCRYPTED PRIVATE KEY-----", claims=CLAIMS, error="InvalidKey")
    probe("PS256", rsa[1].read_text(), token=issue("RS256", rsa[0]), error="InvalidHeader")

    # An embedded JWK cannot override the recipient's trusted key.
    foreign = key_pair(root, "other", "-algorithm", "EC", "-pkeyopt", "ec_paramgen_curve:prime256v1")
    jwk = probe("ES256", foreign[0].read_text(), claims=CLAIMS)["jwk"]
    header = {"alg": "ES256", "typ": "JWT", "jwk": jwk}
    token = probe("ES256", foreign[0].read_text(), claims=CLAIMS, header=header)["token"]
    probe("ES256", public.read_text(), token=token, error="InvalidSignature")
    # A token cannot choose the key directly or redirect a lookup. The
    # trusted set alone maps its key ID to a specific public key.
    trusted = probe("ES256", private.read_text(), claims=CLAIMS)["jwk"]
    keys = {"keys": [{**trusted, "kid": "primary"}, {**jwk, "kid": "secondary"}]}
    header.update(kid="primary", jku="https://keys.invalid/")
    token = issue("ES256", foreign[0], header=json.dumps(header).encode())
    probe("ES256", jwks=keys, token=token, error="InvalidSignature")
    header.update(kid="secondary")
    token = issue("ES256", foreign[0], header=json.dumps(header).encode())
    assert probe("ES256", jwks=keys, token=token) == CLAIMS


def main(root):
    rsa = key_pair(root, "rsa", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048")
    check_rsa_components(root, rsa[0])
    for kind in ["RS", "PS"]:
        for bits in ["256", "384", "512"]:
            check_algorithm(kind + bits, *rsa)
    for alg, (curve, _, _) in CURVES.items():
        ec = key_pair(root, alg, "-algorithm", "EC", "-pkeyopt", "ec_paramgen_curve:" + curve)
        check_algorithm(alg, *ec)
        check_point_encodings(alg, *ec)
        if alg == "ES256":
            check_validation(*ec)
            check_key_binding(root, rsa, ec)


if __name__ == "__main__":
    with TemporaryDirectory() as temp:
        main(Path(temp))
