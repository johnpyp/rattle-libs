"""Check the public reader against the OpenSSL CLI with ephemeral test keys."""

import base64
import os
import re
import subprocess
import sys


def openssl(*args, data=b""):
    return subprocess.run(
        ["openssl", *args],
        input=data,
        env={**os.environ, "OPENSSL_CONF": os.devnull, "LC_ALL": "C"},
        check=True,
        capture_output=True,
        timeout=20,
    ).stdout


def check(role, pem, *expected):
    # Accept no components only when rejection is the expected result.
    data = pem + b"\0" + b" ".join(base64.b64encode(value) for value in expected)
    subprocess.run([sys.argv[1], role], input=data, check=True, timeout=10)


def components(pem):
    """Use the reference decoder's offsets, header sizes and types."""
    layout = openssl("asn1parse", data=pem)
    der = base64.b64decode(b"".join(pem.splitlines()[1:-1]), validate=True)
    for offset, header, length, kind in re.findall(
        rb"(\d+):d=\d+\s+hl=(\d+)\s+l=\s*(\d+)\s+prim:\s+([A-Z ]+)", layout
    ):
        start = int(offset) + int(header)
        field = der[start : start + int(length)]
        if kind.strip() == b"INTEGER":
            yield field.lstrip(b"\0")
        elif kind.strip() == b"OCTET STRING":
            yield field
        elif kind.strip() == b"BIT STRING":
            assert field[0] == 0
            yield field[1:]


def check_pair(private, *, curve=None, compressed=False):
    # Some versions write an uncompressed SPKI unless explicitly asked to
    # retain compressed points when converting from a private-key document.
    options = ("-ec_conv_form", "compressed") if compressed else ()
    traditional = openssl("pkey", "-traditional", *options, data=private)
    public = openssl("pkey", "-pubout", *options, data=private)
    version, *values = components(traditional)
    if curve:
        assert version == b"\1" and len(values) == 2
        d, point = values
        assert (point[0] in (2, 3)) == compressed
        assert list(components(public)) == [point]
        fields = (curve.encode(), d, point)
        check("public", public, curve.encode(), point)
    else:
        assert version == b"" and len(values) == 8
        fields = values
        check("public", public, *fields[:2])
    check("private", private, *fields)
    check("private", traditional.replace(b"\n", b"\r\n"), *fields)
    check("private", public)
    check("public", private)
    check("private", private + traditional)
    check("public", public + b"unexpected\n")


def main():
    check_pair(openssl("genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048"))
    for curve, name in (("prime256v1", "P-256"), ("secp384r1", "P-384"), ("secp521r1", "P-521")):
        private = openssl("genpkey", "-algorithm", "EC", "-pkeyopt", "ec_paramgen_curve:" + curve)
        check_pair(private, curve=name)
        compressed = openssl("pkey", "-ec_conv_form", "compressed", data=private)
        check_pair(compressed, curve=name, compressed=True)
        scalar_only = openssl("ec", "-no_public", data=private)
        _, d = components(scalar_only)
        check("private", scalar_only, name.encode(), d)
        check("private", openssl("ec", "-conv_form", "hybrid", data=private))
        check("private", openssl("ec", "-param_enc", "explicit", data=private))


if __name__ == "__main__":
    main()
