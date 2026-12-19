"""Compare both Base64 alphabets and padding modes with the Python codec."""

import base64
from itertools import product
import random
import subprocess
import sys


def run(raw, *args, check=True):
    return subprocess.run([sys.argv[1], *args], input=raw, check=check, capture_output=True)


def main():
    rng = random.Random(4648)
    values = [b"", b"f", b"fo", b"foo", b"\xfb\xff", bytes(range(256))]
    values += [rng.randbytes(n) for n in (31, 32, 33, 511, 1024, 65535, 65536, 65537)]
    for url, bare in product((False, True), repeat=2):
        args = []
        if url:
            args.append("--url-safe")
        if bare:
            args.append("--no-pad")
        alphabet = b"-_" if url else None
        for data in values:
            canonical = base64.b64encode(data, altchars=alphabet)
            wire = canonical.rstrip(b"=") if bare else canonical
            assert run(data, *args).stdout == wire
            assert run(wire, *args, "--decode").stdout == data

        # Python's decoder accepts some nonzero pad bits. This codec requires the
        # unique spelling checked by the quantum contract in both modes.
        invalid = [
            b"Zg==" if bare else b"Zg",
            b"Zh" if bare else b"Zh==",
            b"Zm9" if bare else b"Zm9=",
            b"AA+A" if url else b"AA-A",
            b"AA/A" if url else b"AA_A",
            b"Z g=",
            b"AA=A",
            b"A\xffAA",
        ]
        for wire in invalid:
            result = run(wire, *args, "--decode", check=False)
            assert result.returncode and not result.stdout


if __name__ == "__main__":
    main()
