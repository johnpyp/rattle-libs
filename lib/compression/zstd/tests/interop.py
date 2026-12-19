"""Round-trip generated data through the system's native zstd library on Linux."""

import ctypes as c
import random
import subprocess
import sys

lib = c.CDLL("libzstd.so.1")
P, N, I = c.c_void_p, c.c_size_t, c.c_int
COMPRESSION_LEVEL = 100
CONTENT_SIZE_FLAG = 200
CHECKSUM_FLAG = 201


def bind(name, *args, result=N):
    fn = getattr(lib, name)
    fn.argtypes = list(args)
    fn.restype = result
    return fn


new_decoder = bind("ZSTD_createDCtx", result=P)
free_decoder = bind("ZSTD_freeDCtx", P)
unpack = bind("ZSTD_decompress_usingDict", P, P, N, P, N, P, N)
new_context = bind("ZSTD_createCCtx", result=P)
free = bind("ZSTD_freeCCtx", P)
bound = bind("ZSTD_compressBound", N)
option = bind("ZSTD_CCtx_setParameter", P, I, I)
load = bind("ZSTD_CCtx_loadDictionary", P, P, N)
compress = bind("ZSTD_compress2", P, P, N, P, N)
is_error = bind("ZSTD_isError", N, result=I)
error_name = bind("ZSTD_getErrorName", N, result=c.c_char_p)
train = bind("ZDICT_trainFromBuffer", P, N, P, P, c.c_uint)


def checked(result):
    if is_error(result):
        raise AssertionError(error_name(result))
    return result


def frame(data, level, dictionary=b"", *, checksum=False, size=True):
    out = c.create_string_buffer(bound(len(data)))
    ctx = new_context()
    try:
        checked(option(ctx, COMPRESSION_LEVEL, level))
        checked(option(ctx, CONTENT_SIZE_FLAG, int(size)))
        checked(option(ctx, CHECKSUM_FLAG, int(checksum)))
        if dictionary:
            checked(load(ctx, dictionary, len(dictionary)))
        n = checked(compress(ctx, out, len(out), data, len(data)))
        return out.raw[:n]
    finally:
        free(ctx)


def exchange(data, mode="decode", dictionary=b"", kind="raw"):
    return subprocess.run(
        [sys.argv[1], mode, str(len(dictionary)), kind],
        input=dictionary + data,
        capture_output=True,
        timeout=5,
        check=False,
    )


def match(data, wire, label, dictionary=b"", kind="raw"):
    for mode in ("decode", "fragments"):
        result = exchange(wire, mode, dictionary, kind)
        if result.returncode or result.stdout != data:
            raise AssertionError(
                (mode, label, result.stderr[:250], len(data), len(wire), wire[:24].hex())
            )


def round_trip(data, dictionary=b"", kind="raw"):
    for mode in ("encode", "stream"):
        result = exchange(data, mode, dictionary, kind)
        assert not result.returncode, result.stderr[:500]
        encoded = result.stdout
        decoder = new_decoder()
        try:
            out = c.create_string_buffer(len(data))
            n = checked(
                unpack(decoder, out, len(data), encoded, len(encoded), dictionary, len(dictionary))
            )
            assert out.raw[:n] == data
        finally:
            free_decoder(decoder)
        match(data, encoded, (mode, len(data)), dictionary, kind)


def dictionaries(samples):
    raw = b"".join(samples[:24])
    sizes = (N * len(samples))(*map(len, samples))
    out = c.create_string_buffer(4096)
    n = checked(train(out, len(out), b"".join(samples), sizes, len(samples)))
    return [("raw", raw), ("trained", out.raw[:n])]


def main():
    rng = random.Random(14372)
    samples = [
        f"entry/{i:03}/shader texture {i % 7} · mip level {i % 13} file ".encode()
        + rng.randbytes(i % 64)
        + b" " * 17
        for i in range(512)
    ]
    tests = [
        b"",
        b"123",
        b"c" * 700000,
        b"rattle compression" * 11924,
        bytes(range(256)) * 1937,
        bytes(rng.randrange(13) for _ in range(328823)),
        b"".join(samples) * 12,
        rng.randbytes(137323),
        bytes(rng.randrange(32, 125) for _ in range(11383)),
        bytes(rng.randrange(132, 225) for _ in range(971)),
        bytes(rng.randrange(32, 127) for _ in range(220100)),
        bytes(rng.randrange(137, 249) for _ in range(202301)),
        bytes(rng.randrange(256) if rng.random() > 0.45 else 42 for _ in range(140017)),
    ]
    for i, data in enumerate(tests):
        round_trip(data)
        for level in (-4, 1, 3, 9, 17):
            wire = frame(data, level, checksum=i % 2 == 0, size=level != 3)
            match(data, wire, (i, level))
    for n in (7, 31, 32, 255, 256, 1023, 1024, 16383, 16384, 65791, 65792, 131071, 131072, 131073):
        data = bytes(rng.randrange(97, 121) for _ in range(n))
        round_trip(data)
        match(data, frame(data, 6, checksum=True), ("boundary", n))
    for kind, dictionary in dictionaries(samples):
        for i in (7, 401):
            data = samples[i] * 2 + b"".join(samples[i : i + 24]) * 13
            round_trip(data, dictionary, kind)
            wire = frame(data, 12, dictionary, checksum=True)
            match(data, wire, (kind, i), dictionary, kind)
            if kind == "trained":
                assert exchange(wire).returncode


if __name__ == "__main__":
    main()
