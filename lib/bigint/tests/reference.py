"""Compare a deterministic integer corpus with Python's arbitrary-precision integers."""

import math
import random
import struct
import subprocess
import sys

ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyz"


def digits(value, base):
    if value < 0:
        return "-" + digits(-value, base)
    out = []
    while value:
        value, digit = divmod(value, base)
        out.append(ALPHABET[digit])
    return "".join(reversed(out)) or "0"


def reference(a, b, shift, radix):
    quotient = abs(a) // abs(b)
    if (a < 0) != (b < 0):
        quotient = -quotient
    residue = a % (1 << shift)
    signed = residue - (1 << shift) if shift and residue >= (1 << (shift - 1)) else residue
    try:
        rounded = float(a)
    except OverflowError:
        rounded = -math.inf if a < 0 else math.inf
    bits = int.from_bytes(struct.pack(">d", rounded), "big")
    return (a, b, a + b, a - b, a * b, quotient, a - b * quotient, a & b, a | b, a ^ b,
            ~a, a << shift, a >> shift, signed, residue, digits(a, radix), bits)


def cases():
    rng = random.Random(0x1A2B3C)
    for width in (0, 1, 5, 31, 32, 33, 53, 54, 63, 64, 65, 97, 127, 128, 192, 256, 511, 1023, 1024, 1025, 2049, 4097):
        for delta in (-1, 0, 1):
            for sign in (-1, 1):
                value = sign * ((1 << width) + delta)
                yield value, sign * ((1 << (width // 2)) + 1), width, rng.randint(2, 36)
    # Quotient estimation and product carries at limb boundaries.
    word = 1 << 32
    for top in (1, word // 2, word - 1):
        for mid in (0, 1, word - 1):
            divisor = (top * word + mid) * word + 7
            for q in (1, word - 1, word + 1, word * word - 1):
                yield divisor * q - 1, divisor, 63, 36
    for i in range(900):
        size = rng.randrange(1, 2049)
        other = rng.randrange(1, size + 1)
        a = rng.choice((-1, 1)) * rng.getrandbits(size)
        b = rng.choice((-1, 1)) * (rng.getrandbits(other) or 1)
        yield a, b, rng.randrange(size + 64), 2 + (i % 35)


def main():
    vectors = list(cases())
    input_text = "".join(f"{a} {b} {shift} {base}\n" for a, b, shift, base in vectors)
    run = subprocess.run([sys.argv[1]], input=input_text, text=True, stdout=subprocess.PIPE,
                         check=True, timeout=30)
    actual = run.stdout.splitlines()
    assert len(actual) == len(vectors)
    for index, (case, row) in enumerate(zip(vectors, actual)):
        expected = " ".join(map(str, reference(*case)))
        assert row == expected, (index, case, expected, row)


if __name__ == "__main__":
    main()
