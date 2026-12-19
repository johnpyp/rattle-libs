"""Exchange CBOR sequences with the standalone Rattle consumer.

Bazel needs only Python's standard library. Pass --cbor2 for the additional
seeded cross-language checks against cbor2 5.7.1.
"""

import io
import math
import random
import struct
import subprocess
import sys


def exchange(binary, data, native=False):
    cmd = [binary, "native"] if native else [binary]
    return subprocess.run(cmd, input=data, stdout=subprocess.PIPE, check=True).stdout


def fixture(binary):
    # Encoded independently with cbor2 5.7.1. These maps use text keys, so
    # its length-first ordering agrees with the core ordering for this case.
    ordinary = bytes.fromhex(
        "a8646e616d6566e78f8ae7919a6673616d706c6543007fff65636f756e74c250"
        "800000000000000000000000000000ff6564656c7461c3502000000000000000"
        "000000000000006067686973746f727983fb3ff8000000000000fb8000000000"
        "000000fbbff199999999999a66616374697665f5656e6f746573f66773656e73"
        "6f7273a26474656d708218c819012c617880"
    )
    preferred = bytes.fromhex(
        "a8646e616d6566e78f8ae7919a65636f756e74c2508000000000000000000000"
        "00000000ff6564656c7461c35020000000000000000000000000000060656e6f"
        "746573f666616374697665f56673616d706c6543007fff67686973746f727983"
        "f93e00f98000fbbff199999999999a6773656e736f7273a26178806474656d70"
        "8218c819012c"
    )
    indefinite = b"\xbf" + ordinary[1:] + b"\xff"
    for mode in (False, True):
        actual = exchange(binary, ordinary + preferred + indefinite, mode)
        assert actual == preferred * 3, actual.hex()


def binary16(binary):
    # Widen in Python and narrow in Rattle. Non-numeric payloads have a
    # separate bit-for-bit check in the Rattle unit suite.
    input_bytes, expected = bytearray(), bytearray()
    for bits in range(1 << 16):
        half = bits.to_bytes(2, "big")
        (x,) = struct.unpack(">e", half)
        if not math.isnan(x):
            input_bytes.extend(b"\xfb" + struct.pack(">d", x))
            expected.extend(b"\xf9" + half)
    assert exchange(binary, input_bytes, True) == expected


def cross_check(binary):
    import cbor2

    rng = random.Random(8949)
    data = []
    for i in range(512):
        record = dict(
            name=rng.choice(["", "大阪", "A\x00B", "🚂", "ç", "χ" * 200]),
            sample=rng.randbytes(rng.randrange(512)),
            count=rng.getrandbits(rng.randrange(129)),
            delta=rng.getrandbits(128) - 2**127,
            history=[-0.0, 0.5, 1 / 3, 2**-24, float(i), rng.random()],
            active=bool(i % 2),
            sensors={"no": [], "temperature": [i, rng.getrandbits(16)]},
        )
        if i % 3:
            record["notes"] = None if i % 3 == 1 else "ok"
        data.append(record)
    native = [
        {10: b"abc", -1: True, "no": cbor2.CBORTag(60000, [42, None])},
        {"x": [0, -2**64, 2**384, -(2**385)]},
        [cbor2.undefined, b"", cbor2.CBORSimpleValue(42)],
    ]
    for mode, items in ((False, data), (True, data), (True, native)):
        stream = b"".join(cbor2.dumps(record) for record in items)
        result = exchange(binary, stream, mode)
        if items is data:
            assert result == b"".join(cbor2.dumps(row, canonical=True) for row in items)
        source = io.BytesIO(result)
        reader = cbor2.CBORDecoder(source)
        for row in items:
            assert reader.decode() == row
        assert source.read() == b""
    print(f"Verified {len(data)} typed and {len(data)+len(native)} native items with cbor2.")


if __name__ == "__main__":
    fixture(sys.argv[1])
    binary16(sys.argv[1])
    if "--cbor2" in sys.argv[2:]:
        cross_check(sys.argv[1])
