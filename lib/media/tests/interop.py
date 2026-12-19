"""Synthetic still-image checks over a real client, optionally using FFmpeg."""

import random
import struct
import subprocess
import sys
import zlib


def exchange(op, blob):
    return subprocess.check_output([sys.argv[1], op], input=blob, timeout=10)


def chunk(kind, payload):
    return (struct.pack(">I", len(payload)) + kind + payload
            + struct.pack(">I", zlib.crc32(kind + payload)))


def source_png(width, height, pixels, exif=b""):
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    payload = b"".join(b"\0" + pixels[i:i + 4 * width]
                       for i in range(0, len(pixels), 4 * width))
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + (chunk(b"eXIf", exif) if exif else b"")
            + chunk(b"IDAT", zlib.compress(payload)) + chunk(b"IEND", b""))


def unpack_gif(blob):
    assert blob[:6] == b"GIF89a"
    width, height, flags, _, _ = struct.unpack_from("<HHBBB", blob, 6)
    size = 2 << (flags & 7)
    colors = [blob[13 + 3 * i:16 + 3 * i] + b"\xff" for i in range(size)]
    off = 13 + 3 * size
    if blob[off] == 0x21:
        assert blob[off:off + 3] == b"\x21\xf9\x04"
        colors[blob[off + 6]] = bytes(4)
        off += 8
    assert blob[off] == 0x2c and blob[off + 9] == 0
    assert struct.unpack_from("<HHHH", blob, off + 1) == (0, 0, width, height)
    initial = blob[off + 10]
    off += 11
    data = bytearray()
    while blob[off]:
        n = blob[off]
        off += 1
        data.extend(blob[off:off + n])
        off += n
    assert blob[off:] == b"\0;"
    clear = 1 << initial
    bits = initial + 1
    out = bytearray()
    at = 0
    previous = b""
    while True:
        start = at // 8
        word = int.from_bytes(data[start:start + 3], "little")
        code = (word >> (at % 8)) & ((1 << bits) - 1)
        at += bits
        assert at <= 8 * len(data)
        if code == clear:
            table = [bytes([n]) for n in range(clear)] + [None, None]
            bits = initial + 1
            previous = b""
        elif code == clear + 1:
            break
        else:
            value = previous + previous[:1] if code == len(table) else table[code]
            out.extend(value)
            if previous and len(table) < 4096:
                table.append(previous + value[:1])
                if len(table) == 1 << bits and bits < 12:
                    bits += 1
            previous = value
    assert len(out) == width * height
    return b"".join(colors[index] for index in out)


def patterns():
    rng = random.Random(238)
    for w, h, count in [(1, 1, 1), (1, 211, 2), (53, 1, 4), (27, 29, 16), (329, 241, 256)]:
        palette = [bytes(4)] + [bytes([i, 0, 255 - i, 255]) for i in range(1, count)]
        pixels = b"".join(rng.choice(palette) for _ in range(w * h))
        png = source_png(w, h, pixels)
        assert exchange("reader", png) == pixels
        assert unpack_gif(exchange("gif", png)) == pixels
        assert exchange("rgba", exchange("indexed", png)) == pixels
        bitmap = exchange("bmp", png)
        assert bitmap[:2] == b"BM"
        assert struct.unpack_from("<I", bitmap, 2)[0] == len(bitmap)
        offset = struct.unpack_from("<I", bitmap, 10)[0]
        assert struct.unpack_from("<iiHHI", bitmap, 18) == (w, h, 1, 32, 3)
        bgra = bitmap[offset:]
        for y in range(h):
            start = (h - 1 - y) * 4 * w
            row = bgra[start:start + w * 4]
            for c in range(4):
                target = [2, 1, 0, 3][c]
                assert row[c::4] == pixels[y * w * 4 + target:(y + 1) * w * 4:4]
        assert exchange("rgba", bitmap) == pixels


def orientation():
    pixels = bytes(range(24))
    tiff = (b"II" + struct.pack("<HIH", 42, 8, 1)
            + struct.pack("<HHIII", 274, 3, 1, 6, 0))
    source = source_png(3, 2, pixels, tiff)
    upright = b"".join(pixels[i:i + 4] for i in [12, 0, 16, 4, 20, 8])
    assert exchange("rgba", source) == upright
    output = exchange("png", source)
    assert b"eXIf" not in output
    assert exchange("rgba", output) == upright


def color():
    rgba = bytes([128, 0, 255, 64])
    plain = source_png(1, 1, rgba)
    linear = plain[:33] + chunk(b"cICP", bytes([1, 8, 0, 1])) + plain[33:]
    assert exchange("rgba", linear) == rgba
    assert b"cICP" in exchange("png", linear)
    srgb = exchange("srgb", linear)
    assert b"cICP" not in srgb
    assert exchange("rgba", srgb) == bytes([188, 0, 255, 64])

    # A multi-block GIF color profile. Recover the raw
    # profile independently of the metadata reader in the client.
    icc = bytearray(768)
    struct.pack_into(">I", icc, 0, len(icc))
    icc[8:10] = b"\x04\x40"
    icc[12:24] = b"mntrRGB XYZ "
    icc[36:40] = b"acsp"
    struct.pack_into(">I4sII", icc, 128, 1, b"cicp", 144, 12)
    icc[144:156] = b"cicp" + bytes(4) + bytes([1, 8, 0, 1])
    pixels = source_png(1, 1, bytes([128, 0, 255, 255]))
    tagged = pixels[:33] + chunk(b"iCCP", b"profile\0\0" + zlib.compress(icc)) + pixels[33:]
    gif = exchange("gif", tagged)
    marker = b"\x21\xff\x0bICCRGBG1012"
    i = gif.index(marker) + len(marker)
    body = bytearray()
    while gif[i]:
        n = gif[i]
        body += gif[i + 1:i + 1 + n]
        i += 1 + n
    assert body == icc
    converted = exchange("srgb", gif)
    assert b"iCCP" not in converted
    assert exchange("rgba", converted) == bytes([188, 0, 255, 255])


def external():
    """Exercise two independent decoder paths against the same bitstreams."""
    from pathlib import Path
    from tempfile import TemporaryDirectory

    tool = ["ffmpeg", "-nostdin", "-v", "error", "-filter_threads", "1", "-threads", "1"]
    width, height = 113, 79
    pixels = bytes(v & 255 for y in range(height) for x in range(width)
                   for v in (13 * x + 4 * y, x + 8 * y, x * 5 + y, 5 * x + 13 * y))
    source = source_png(width, height, pixels)
    gray = source_png(width, height, b"".join(
        bytes([v, v, v, 255]) for v in pixels[::4]
    ))

    with TemporaryDirectory() as tmp:
        def compare(label, encoded, tolerance=0, hidden=False):
            path = Path(tmp) / label
            path.write_bytes(encoded)
            expected = subprocess.check_output([
                *tool, "-noautorotate", "-i", str(path), "-frames:v", "1",
                "-threads", "1", "-pix_fmt", "rgba", "-f", "rawvideo", "pipe:1",
            ], timeout=10)
            actual = exchange("rgba", encoded)
            assert len(actual) == len(expected) == width * height * 4, label
            for i, (a, b) in enumerate(zip(actual, expected, strict=True)):
                if hidden and i % 4 < 3 and expected[i | 3] == 0:
                    continue
                assert abs(a - b) <= tolerance, (label, i // 4, i % 4, a, b)
            print(label, "ok")
            return expected

        for codec in ("png", "indexed", "webp", "bmp", "tiff", "gif"):
            extension = "png" if codec == "indexed" else codec
            compare(f"rattle-{codec}.{extension}", exchange(codec, source), hidden=codec == "gif")
        for codec in ("jpeg", "progressive"):
            encoded = exchange(codec, gray)
            reference = compare(f"rattle-{codec}.jpg", encoded, tolerance=2)
            # Independent linear-light area average. Reducing in the DCT
            # first would mix the gamma-encoded values and darken this pixel.
            samples = [v / 255 for v in reference[::4]]
            light = sum(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4
                        for x in samples) / len(samples)
            code = 12.92 * light if light <= 0.0031308 else 1.055 * light ** (1 / 2.4) - 0.055
            average = round(255 * code)
            result = exchange("linear", encoded)
            assert len(result) == 4 and result[3] == 255
            assert all(abs(v - average) <= 1 for v in result[:3]), (codec, result, average)

        def encode(codec, pixel_format, *options):
            return subprocess.check_output([
                *tool, "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{width}x{height}",
                "-i", "pipe:0", "-frames:v", "1", "-c:v", codec, "-pix_fmt", pixel_format,
                *options, "-threads", "1", "-f", "image2pipe", "pipe:1",
            ], input=pixels, timeout=10)

        for compression in ("raw", "lzw", "packbits", "deflate"):
            data = encode("tiff", "rgba", "-compression_algo", compression)
            compare(f"ffmpeg-{compression}.tiff", data)
        for codec, pixel_format in (("png", "rgba64be"), ("tiff", "rgba64le")):
            compare(f"ffmpeg-16.{codec}", encode(codec, pixel_format), tolerance=1)
        compare("ffmpeg.bmp", encode("bmp", "bgr24"))
        compare("ffmpeg.gif", encode("gif", "rgb8"))


if __name__ == "__main__":
    patterns()
    orientation()
    color()
    if "--external" in sys.argv[2:]:
        external()
