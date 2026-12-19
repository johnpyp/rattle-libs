"""Every compressed input crosses the Rattle / system zlib boundary."""

import gzip
import random
import struct
import subprocess
import sys
import zlib


def packet(data):
    return struct.pack("<I", len(data)) + data


def rattle(fmt, mode, inputs, dictionary=b"", bits=15):
    wire = packet(dictionary) + b"".join(map(packet, inputs))
    reply = subprocess.check_output(
        [sys.argv[1], fmt, mode, str(bits)], input=wire, timeout=20
    )
    cursor = 0
    outputs = []
    for _ in inputs:
        size = struct.unpack_from("<I", reply, cursor)[0]
        cursor += 4
        if size == 0xFFFFFFFF:
            outputs.append(None)
        else:
            outputs.append(reply[cursor : cursor + size])
            cursor += size
    assert cursor == len(reply)
    return outputs


def corpus(rng):
    data = [
        b"",
        b"x",
        b"123456789",
        bytes(range(256)) * 256,
        b"\0" * (1 << 20),
        b"the quick brown fox jumps over the lazy dog\n" * 1591,
        bytes(rng.randrange(7) for _ in range(40000)),
    ]
    for size in [2, 3, 63, 64, 257, 258, 259, 32767, 32768, 32769, 65535, 65536]:
        data.append(rng.randbytes(size))
    return data


def containers(values):
    for fmt, bits in [("raw", -15), ("zlib", 15), ("gzip", 31)]:
        for level in ["stored", "fast", "balanced", "best"]:
            emitted = rattle(fmt, level, values)
            for i, (wire, value) in enumerate(zip(emitted, values)):
                reader = zlib.decompressobj(bits)
                assert reader.decompress(wire) + reader.flush() == value, (fmt, level, i)
                assert reader.eof and not reader.unused_data
            if level == "balanced":
                assert len(emitted[4]) < 2000

        codec = zlib.compressobj(wbits=bits)
        oversized = codec.compress(b"x" * ((1 << 20) + 1)) + codec.flush()
        for mode in ["decode", "fragmented"]:
            assert rattle(fmt, mode, [oversized]) == [None]

        cases = []
        for level in [0, 1, 6, 9]:
            for strategy in [zlib.Z_DEFAULT_STRATEGY, zlib.Z_FIXED, zlib.Z_HUFFMAN_ONLY, zlib.Z_RLE]:
                for data in values:
                    codec = zlib.compressobj(level, zlib.DEFLATED, bits, 8, strategy)
                    middle = len(data) // 2
                    wire = codec.compress(data[:middle]) + codec.flush(zlib.Z_SYNC_FLUSH)
                    wire += codec.compress(data[middle:]) + codec.flush()
                    cases.append((wire, data))
            for mode in ["decode", "fragmented"]:
                decoded = rattle(fmt, mode, [wire for wire, _ in cases])
                for i, (actual, (_, expected)) in enumerate(zip(decoded, cases)):
                    assert actual == expected, (fmt, level, i, mode)
            cases.clear()


def dictionaries(rng):
    dictionary = rng.randbytes(48000)
    values = [dictionary[-4096:], b"", b"abc" * 1024, dictionary[-100:] * 64]
    for fmt, bits in [("raw-dict", -15), ("zlib-dict", 15)]:
        emitted = rattle(fmt, "best", values, dictionary)
        assert len(emitted[0]) < 128
        cases = []
        for wire, data in zip(emitted, values):
            reader = zlib.decompressobj(bits, zdict=dictionary)
            assert reader.decompress(wire) + reader.flush() == data
            assert reader.eof and not reader.unused_data
            codec = zlib.compressobj(wbits=bits, zdict=dictionary)
            cases.append(codec.compress(data) + codec.flush())
        assert rattle(fmt, "decode", cases, dictionary) == values


def messages(rng):
    seed = rng.randbytes(4096)
    values = [b"", b"Hello", b"Hello", seed, seed, seed[-120:], b"a" * 50000, b""]
    trailer = b"\0\0\xff\xff"
    for bits in range(8, 16):
        # zlib may promote an 8-bit encoder window to 9. Only exercise its
        # decoder in that direction, with an explicit 8-bit window.
        reader = zlib.decompressobj(-bits)
        emitted = rattle("message", "balanced", values, bits=bits)
        for wire, value in zip(emitted, values):
            assert reader.decompress(wire + trailer) == value
            assert not reader.eof and not reader.unused_data
        if bits >= 9:
            codec = zlib.compressobj(wbits=-bits)
            cases = []
            for value in values:
                wire = codec.compress(value) + codec.flush(zlib.Z_SYNC_FLUSH)
                assert wire.endswith(trailer)
                cases.append(wire[:-4])
            assert rattle("message", "decode", cases, bits=bits) == values


def members():
    values = [b"first", b"", b"third" * 1000]
    wire = rattle("gzip-header", "balanced", values)
    assert gzip.decompress(b"".join(wire)) == b"".join(values)
    for member, value in zip(wire, values):
        assert zlib.decompress(member, 31) == value
    members = [gzip.compress(value, mtime=i) for i, value in enumerate(values)]
    for mode in ["decode", "fragmented"]:
        assert rattle("gzip", mode, [b"".join(members)]) == [b"".join(values)]


if __name__ == "__main__":
    subprocess.run([sys.argv[2]], check=True, timeout=5)
    rng = random.Random(1951)
    containers(corpus(rng))
    dictionaries(rng)
    messages(rng)
    members()
