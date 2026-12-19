"""Generate independent PNG sample layouts, then read Rattle output with zlib."""

from itertools import product
import random
import struct
import subprocess
import sys
import zlib


SIGNATURE = b"\x89PNG\r\n\x1a\n"
CHANNELS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
DEPTHS = {0: (1, 2, 4, 8, 16), 2: (8, 16), 3: (1, 2, 4, 8), 4: (8, 16), 6: (8, 16)}
ADAM7 = [(0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4),
         (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2)]


def u32(value):
    return struct.pack(">I", value)


def chunk(kind, data):
    return u32(len(data)) + kind + data + u32(zlib.crc32(kind + data))


def predict(method, left, up, corner):
    p = left + up - corner
    paeth = min((left, up, corner), key=lambda v: abs(p - v))
    return [0, left, up, (left + up) // 2, paeth][method]


def scanline(row, prev, step, method):
    filtered = bytearray([method])
    for i, sample in enumerate(row):
        a, c = (row[i - step], prev[i - step]) if i >= step else (0, 0)
        filtered.append((sample - predict(method, a, prev[i], c)) % 256)
    return filtered


def fixture(width, height, kind, depth, interlaced):
    rng = random.Random(width * 241 + kind * 19 + depth)
    channels = CHANNELS[kind]
    total = (1 << depth) - 1
    pixels = [tuple(rng.randrange(total + 1) for _ in range(channels))
              for _ in range(width * height)]
    palette = [bytes([i, 255 - i, i ^ 90, (i * 73) % 256]) for i in range(256)]
    header = struct.pack(">IIBBBBB", width, height, depth, kind, 0, 0, interlaced)
    wire = SIGNATURE + chunk(b"IHDR", header)
    if kind == 3:
        wire += chunk(b"PLTE", b"".join(p[:3] for p in palette[:total + 1]))
        wire += chunk(b"tRNS", bytes(p[3] for p in palette[:total + 1]))
    if kind in (0, 2):
        wire += chunk(b"tRNS", b"".join(struct.pack(">H", n) for n in pixels[0]))

    def expected(sample):
        if kind == 3:
            return palette[sample[0]]
        values = [(v * 255 + total // 2) // total for v in sample]
        rgb = values[:3] if kind in (2, 6) else [values[0]] * 3
        alpha = values[-1] if kind in (4, 6) else (0 if sample == pixels[0] else 255)
        return bytes(rgb + [alpha])

    raw = bytearray()
    for x0, y0, dx, dy in ADAM7 if interlaced else [(0, 0, 1, 1)]:
        if x0 >= width or y0 >= height:
            continue
        cols = range(x0, width, dx)
        prev = bytes((len(cols) * channels * depth + 7) // 8)
        for y in range(y0, height, dy):
            samples = [n for x in cols for n in pixels[y * width + x]]
            bits = "".join(format(v, f"0{depth}b") for v in samples)
            bits += "0" * (-len(bits) % 8)
            row = int(bits, 2).to_bytes(len(bits) // 8, "big")
            raw += scanline(row, prev, max(1, channels * depth // 8), y % 5)
            prev = row
    stream = zlib.compress(raw)
    wire += chunk(b"IDAT", b"")
    for at in range(0, len(stream), 13):
        wire += chunk(b"IDAT", stream[at:at + 13])
    return wire + chunk(b"IEND", b""), b"".join(map(expected, pixels))


def unpack_png(wire):
    assert wire.startswith(SIGNATURE)
    data = bytearray()
    offset = 8
    while offset < len(wire):
        length = int.from_bytes(wire[offset:offset + 4], "big")
        kind = wire[offset + 4:offset + 8]
        content = wire[offset + 8:offset + 8 + length]
        assert wire[offset:offset + 12 + length] == chunk(kind, content)
        if kind == b"IHDR":
            width, height, depth, color, comp, filt, interlace = struct.unpack(">IIBBBBB", content)
            assert (depth, color, comp, filt, interlace) == (8, 6, 0, 0, 0)
        if kind == b"IDAT":
            data += content
        offset += length + 12
    assert kind == b"IEND"
    raw = zlib.decompress(data)
    row_size = 4 * width
    assert len(raw) == height * (row_size + 1)
    result = bytearray()
    prev = bytes(row_size)
    for pos in range(0, len(raw), row_size + 1):
        row = bytearray()
        for i, v in enumerate(raw[pos + 1:pos + 1 + row_size]):
            a, c = (row[i - 4], prev[i - 4]) if i >= 4 else (0, 0)
            row.append((v + predict(raw[pos], a, prev[i], c)) % 256)
        result.extend(row)
        prev = row
    return result


def run():
    cases = {}
    for (width, height), kind, interlaced in product([(1, 1), (3, 2), (13, 15)], CHANNELS, [0, 1]):
        for depth in DEPTHS[kind]:
            params = width, height, kind, depth, interlaced
            cases[params] = fixture(*params)
    batch = b"".join(u32(len(wire)) + wire for wire, _ in cases.values())
    out = subprocess.run([sys.argv[1]], input=batch, stdout=subprocess.PIPE, check=True).stdout

    def packet():
        nonlocal out
        n = int.from_bytes(out[:4], "big")
        data, out = out[4:4 + n], out[4 + n:]
        return data

    for params, (_, expected) in cases.items():
        assert packet() == expected, params
        assert unpack_png(packet()) == expected, params
    assert not out


if __name__ == "__main__":
    run()
