"""Cross-check a separately built Rattle consumer with Python's binary codecs."""

import binascii
import subprocess
import sys


def run(data, *options, check=True):
    return subprocess.run([sys.argv[1], *options], input=data, capture_output=True, check=check)


def main():
    # The second value is the CBOR encoding of {"code": 42}.
    for data in (b"", b"\xa1\x64code\x18\x2a", bytes(range(256)), bytes(range(256)) * 257):
        lower = binascii.hexlify(data)
        upper = lower.upper()
        assert run(data).stdout == lower
        assert run(data, "--upper").stdout == upper
        mixed = bytearray(lower)
        mixed[::2] = upper[::2]
        assert run(mixed, "--decode").stdout == binascii.unhexlify(mixed) == data

    for invalid in (b"0", b"00zz", b"00 0", b"00\r\n", b"0x12", b"00\xff0"):
        result = run(invalid, "--decode", check=False)
        assert result.returncode and not result.stdout


if __name__ == "__main__":
    main()
