"""Compare a consumer of the public Rattle library with Python's uuid module."""

import hashlib
import random
import subprocess
import sys
import uuid
from concurrent.futures import ThreadPoolExecutor

ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"


def compact(value):
    digits = []
    number = value.int
    while number:
        number, remainder = divmod(number, 62)
        digits.append(ALPHABET[remainder])
    return "".join(reversed(digits)).rjust(22, "0")


def example(binary):
    line = subprocess.check_output([binary], text=True, timeout=5)
    canonical, encoded = line.split()
    value = uuid.UUID(canonical)
    assert value.version == 7 and value.variant == uuid.RFC_4122
    assert compact(value) == encoded
    return value


def stamp(version, data):
    # Version 6+ construction isn't present on all versions of Python.
    raw = bytearray(data)
    raw[6] = (version << 4) | (raw[6] & 15)
    raw[8] = 128 | (raw[8] & 63)
    return uuid.UUID(bytes=bytes(raw))


def reference(value, name):
    ticks = value.int >> 68
    sequence = (value.int >> 50) & 0x3FFF
    node = value.node
    fields = (
        ticks & 0xFFFFFFFF,
        (ticks >> 32) & 0xFFFF,
        ticks >> 48,
        sequence >> 8,
        sequence & 255,
        node,
    )
    v1 = uuid.UUID(fields=fields, version=1)
    v2 = uuid.UUID(fields=((value.int >> 64) & 0xFFFFFFFF, *fields[1:4], 0, node), version=2)
    v6_time = (ticks >> 12).to_bytes(6, "big") + (ticks & 4095).to_bytes(2, "big")
    sha256 = hashlib.sha256(value.bytes + name.encode()).digest()[:16]
    return [
        value,
        compact(value),
        uuid.UUID(bytes_le=value.bytes),
        v1,
        v2,
        uuid.uuid3(value, name),
        uuid.UUID(bytes=value.bytes, version=4),
        uuid.uuid5(value, name),
        stamp(6, v6_time + v1.bytes[8:]),
        stamp(7, value.bytes),
        stamp(8, value.bytes),
        stamp(8, sha256),
    ]


def vectors():
    rng = random.Random(9562)
    numbers = [0, 1, 2**128 - 1]
    numbers.extend(1 << bit for bit in range(128))
    numbers.extend(rng.getrandbits(128) for _ in range(1024))
    names = ["", "www.example.com", "🚀résumé", "a\0b"]
    names.extend("x" * n for n in (39, 40, 47, 48, 49, 103, 104, 111, 112, 113, 257))
    for i, number in enumerate(sorted(numbers)):
        yield uuid.UUID(int=number), names[i % len(names)]


def exchange(binary):
    rows = list(vectors())
    text = "".join(f"{v}\t{compact(v)}\t{name}\n" for v, name in rows)
    output = subprocess.check_output([binary], input=text, text=True, timeout=10)
    lines = output.splitlines()
    assert len(rows) == len(lines)
    previous = ""
    for (value, name), line in zip(rows, lines):
        fields = line.split()
        expected = list(map(str, reference(value, name)))
        assert fields == expected, (value, name, fields, expected)
        assert previous <= fields[1]
        previous = fields[1]


if __name__ == "__main__":
    # Each process starts with fresh generator state.
    with ThreadPoolExecutor(max_workers=4) as pool:
        values = list(pool.map(example, [sys.argv[1]] * 32))
    assert len(set(values)) == len(values)
    exchange(sys.argv[2])
