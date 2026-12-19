"""Reproduce vectors.txt and check all public modes against xxHash v0.8.3.

This is an optional development check. No C code is part of the Bazel targets.
"""

import ctypes as c
import hashlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path


PINS = {
    "xxhash.c": "5c3591fe6e6c86a619eb26760e9520e37a6fd5152882ab5ad93f912e2a855966",
    "xxhash.h": "17973c0dc49d9854ca26caa191f0e12f7a424b68858d9a78de3860d959d85e4b",
    "tests/sanity_test_vectors.h": "e81b5f30744714293c511110b0b6f538516d9432153d8a1cb7dc0d8a73589af7",
}


def official(header):
    kinds = {
        "XXH32": "32",
        "XXH64": "64",
        "XXH3": "x64",
        "XXH128": "x128",
        "XXH3_withSecret": "s64",
        "XXH128_withSecret": "s128",
    }
    for row in header.splitlines():
        if "/* XSUM_" not in row:
            continue
        body, comment = row.split("/* XSUM_")
        name = comment.split("_testdata")[0]
        length, seed, *words = [int(x, 0) for x in re.findall(r"0x[\dA-F]+|\d+", body)]
        if name == "XXH3_generateSecret":
            yield "sample", length, 0, seed, bytes(words).hex()
        else:
            kind = kinds[name]
            width = 4 if kind == "32" else 8
            result = b"".join(x.to_bytes(width, "big") for x in reversed(words))
            yield kind, length, seed, 147 if kind.startswith("s") else 0, result.hex()


def sanity_data():
    state = 2654435761
    for _ in range(65537):
        yield state >> 56
        state = state * 11400714785074694797 % (1 << 64)


class Hash128(c.Structure):
    _fields_ = [("low", c.c_uint64), ("high", c.c_uint64)]


def wrap32(lib, data):
    """An exact 4 GiB stream must retain the large-input merge at length zero."""
    lib.XXH32_createState.restype = c.c_void_p
    lib.XXH32_digest.restype = c.c_uint32
    state = c.c_void_p(lib.XXH32_createState())
    seed = 2**32 - 1
    try:
        if not state or lib.XXH32_reset(state, c.c_uint32(seed)):
            raise ValueError("cannot initialize upstream streaming XXH32")
        for _ in range(65536):
            if lib.XXH32_update(state, data, c.c_size_t(65536)):
                raise ValueError("upstream streaming XXH32 failed")
        return "wrap32", 65536, seed, 0, f"{lib.XXH32_digest(state):08x}"
    finally:
        if state:
            lib.XXH32_freeState(state)


def differential(lib):
    data = bytes(sanity_data())
    seed_values = [0, 1, 2**63 + 37, 2**64 - 1]
    sizes = [136, 137, 143, 144, 191, 192, 193, 255, 320, 1024]
    lengths = list(range(260)) + [511, 512, 513, 1023, 1024, 1025, 4097, 65537]
    for bits, word in [(32, c.c_uint32), (64, c.c_uint64)]:
        fn = getattr(lib, f"XXH{bits}")
        fn.restype = word
        for seed in seed_values:
            for length in lengths:
                result = fn(data, c.c_size_t(length), word(seed))
                yield str(bits), length, word(seed).value, 0, result.to_bytes(bits // 8, "big").hex()
    yield wrap32(lib, data)

    for bits, output in [(64, c.c_uint64), (128, Hash128)]:
        for mode, suffix in [("x", "Seed"), ("s", "Secret"), ("b", "SecretandSeed")]:
            fn = getattr(lib, f"XXH3_{bits}bits_with{suffix}")
            fn.restype = output
            for size in sizes if mode != "x" else [0]:
                block = 64 * ((size - 64) // 8)
                boundaries = [block * n + d for n in [1, 2] for d in [-1, 0, 1]] if size else []
                secret = data[7 : 7 + size]
                for seed in seed_values if mode != "s" else [0]:
                    for length in lengths + boundaries:
                        args = [data, c.c_size_t(length)]
                        if size:
                            args.extend([secret, c.c_size_t(size)])
                        if mode != "s":
                            args.append(c.c_uint64(seed))
                        result = fn(*args)
                        if bits == 128:
                            result = result.low | result.high << 64
                        yield f"{mode}{bits}", length, seed, size, result.to_bytes(bits // 8, "big").hex()

    lib.XXH3_generateSecret_fromSeed.restype = None
    for seed in seed_values:
        out = c.create_string_buffer(192)
        lib.XXH3_generateSecret_fromSeed(out, c.c_uint64(seed))
        yield "derive", 0, seed, 192, out.raw.hex()
    for size in sizes:
        for length in [0, 1, 15, 16, 17, 191, 192, 193, 240, 241, 692, 65537]:
            out = c.create_string_buffer(size)
            if lib.XXH3_generateSecret(out, c.c_size_t(size), data, c.c_size_t(length)):
                raise ValueError("upstream rejected generated secret")
            yield "generate", length, 0, size, out.raw.hex()


def render(rows):
    return "".join(" ".join(map(str, row)) + "\n" for row in rows)


def verify(probe, name, rows):
    count = subprocess.check_output([probe], input=render(rows), text=True)
    if int(count) != len(rows):
        raise ValueError(f"{name}: incomplete coverage")
    print(f"{len(rows)} {name} vectors passed", flush=True)


def main(upstream, probe, *options):
    source = Path(upstream)
    files = {name: (source / name).read_bytes() for name in PINS}
    for name, expected in PINS.items():
        if hashlib.sha256(files[name]).hexdigest() != expected:
            raise ValueError(f"{name} differs from xxHash v0.8.3")
    sanity = list(official(files["tests/sanity_test_vectors.h"].decode()))
    if len(sanity) != 45787:
        raise ValueError("sanity vector count changed")
    with tempfile.TemporaryDirectory() as tmp:
        for name in ("xxhash.c", "xxhash.h"):
            (Path(tmp) / name).write_bytes(files[name])
        library = str(Path(tmp) / "oracle.so")
        subprocess.run(["cc", "-std=c11", "-O2", "-fPIC", "-shared",
                        "xxhash.c", "-o", library], cwd=tmp, check=True)
        extra = list(differential(c.CDLL(library)))

    lengths = {0, 1, 3, 4, 8, 9, 16, 17, 31, 32, 64, 97, 128, 129, 160, 240, 241, 640, 1025, 4160}
    sample = [case for case in sanity if case[1] in lengths or case[0] == "sample"]
    sample.extend(case for case in extra if case[0].startswith("b") and
                  case[1] in (0, 240, 241, 577) and case[3] == 136)
    path = Path(__file__).with_name("vectors.txt")
    if options == ("--write",):
        path.write_text(render(sample))
    if path.read_text() != render(sample):
        raise ValueError("vectors.txt differs from pinned upstream")
    verify(probe, "official", sanity)
    verify(probe, "differential", extra)


if __name__ == "__main__":
    main(*sys.argv[1:])
