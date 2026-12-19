"""Public animation APIs against synthetic FFmpeg and ImageMagick fixtures.

The Bazel test uses only the standard library. Pass --external after the
exchange executable to re-run both directions with local reference codecs.
"""

import struct
import subprocess
import sys
import tempfile
import zlib
from pathlib import Path

# ImageMagick 7.1.2-38, optimized local rectangles and Previous disposal.
GIF = bytes.fromhex(
    "47494638396104000300f10000fc140810fc50f8e00c043cf021ff0b4e45545343415045322e3003"
    "0101000021f904040a0000002c0000000004000300000203848f560021f9040c0a0000002c010001"
    "00010001000002024c010021f9040c0a0000002c00000200010001000002025c010021f9040c0a00"
    "00002c01000000010001000002025401003b"
)

# FFmpeg n9.1, four RGBA frames with the first carried by IDAT.
APNG = bytes.fromhex(
    "89504e470d0a1a0a0000000d4948445200000004000000030806000000b4f4aec600000009704859"
    "7300000000000000010084791773000000086163544c000000040000000292c307fc0000001a6663"
    "544c00000000000000040000000300000000000000000001000a0000cc730cfb0000001549444154"
    "789c63fc23c2f19f0109b02073b00a0000668f02217852e6d40000001a6663544c00000001000000"
    "010000000100000001000000010001000a020094c36cf2000000116664415400000002789c6314f8"
    "13f01f0004dd025d5b91f27e0000001a6663544c0000000300000001000000010000000000000002"
    "0001000a020089337a46000000116664415400000004789c6364b1f9f01f0003ad0231b819cd3f00"
    "00001a6663544c00000005000000010000000100000001000000000001000a000000dea457000000"
    "116664415400000006789c63fcf180e73f0007a102e5449597bb0000000049454e44ae426082"
)


def exchange(operation, data=b""):
    return subprocess.check_output([sys.argv[1], operation], input=data, timeout=10)


def packed(frames, delays, plays):
    return struct.pack("<I", plays) + b"".join(
        struct.pack("<I", delay) + frame
        for frame, delay in zip(frames, delays, strict=True)
    )


def frames(clear=False):
    base = bytes([252, 20, 8, 255]) * 12
    green = bytes([16, 252, 80, 255])
    blue = bytes([4, 60, 240, 255])
    yellow = bytes([248, 224, 12, 255])
    fourth = base[:4] + yellow + base[8:]
    if clear:
        fourth = fourth[:32] + bytes(4) + fourth[36:]
    return [
        base,
        base[:20] + green + base[24:],
        base[:32] + blue + base[36:],
        fourth,
    ]


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))


def indexed(depth, interlaced):
    """Construct packed frame rectangles with a shared palette and alpha."""
    passes = [(0, 0, 1, 1)]
    if interlaced:
        passes = [
            (0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4),
            (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2),
        ]
    palette = [bytes([i, 255 - i, (i * 37) & 255, (i * 83) & 255])
               for i in range(1 << depth)]
    data = b"\x89PNG\r\n\x1a\n" + chunk(
        b"IHDR", struct.pack(">IIBBBBB", 11, 9, depth, 3, 0, 0, interlaced))
    data += chunk(b"acTL", struct.pack(">II", 2, 0))
    data += chunk(b"PLTE", b"".join(c[:3] for c in palette))
    data += chunk(b"tRNS", bytes(c[3] for c in palette))
    previous = [bytes(4)] * 99
    expected = []
    for index, (w, h, x, y) in enumerate([(11, 9, 0, 0), (7, 6, 1, 2)]):
        def sample(col, row):
            return (row * 17 + col * 3 + index) % len(palette)

        data += chunk(b"fcTL", struct.pack(">IIIIIHHBB", index, w, h, x, y, 1, 25, 0, 0))
        scanlines = bytearray()
        for x0, y0, dx, dy in passes:
            for row in range(y0, h, dy):
                samples = [sample(col, row) for col in range(x0, w, dx)]
                if samples:
                    packed_row = bytearray((len(samples) * depth + 7) // 8)
                    for col, value in enumerate(samples):
                        bit = col * depth
                        packed_row[bit // 8] |= value << (8 - depth - bit % 8)
                    scanlines += b"\0" + packed_row
        stream = zlib.compress(scanlines)
        if index == 0:
            data += chunk(b"IDAT", stream)
        else:
            for number, block in enumerate([stream[:3], b"", stream[3:]], 2):
                data += chunk(b"fdAT", struct.pack(">I", number) + block)
        for row in range(h):
            for col in range(w):
                previous[(row + y) * 11 + x + col] = palette[sample(col, row)]
        expected.append(b"".join(previous))
    data += chunk(b"IEND", b"")
    assert exchange("frames", data) == packed(expected, [40, 40], 0)


def external(encoded):
    def run(args, data=b""):
        return subprocess.check_output(args, input=data, timeout=15)

    raw = b"".join(frames())
    expected = packed(frames(), [100] * 4, 2)
    magick = run(["magick", "-delay", "10", "-size", "4x3", "-depth", "8",
                  "rgba:-", "-loop", "2", "-layers", "Optimize", "gif:-"], raw)
    assert exchange("frames", magick) == expected

    with tempfile.TemporaryDirectory() as directory:
        source = Path(directory) / "ref.png"
        ffmpeg = ["ffmpeg", "-v", "error", "-threads", "1"]
        run(ffmpeg + ["-f", "rawvideo", "-s", "4x3", "-pix_fmt", "rgba",
                      "-r", "10", "-i", "-", "-threads", "1", "-c:v", "apng",
                      "-plays", "2", "-f", "apng", str(source)], raw)
        assert exchange("frames", source.read_bytes()) == expected
        source.write_bytes(encoded["apng"])
        rgba = run(ffmpeg + ["-ignore_loop", "1", "-f", "apng", "-i", str(source),
                            "-threads", "1", "-fps_mode", "passthrough",
                            "-pix_fmt", "rgba", "-f", "rawvideo", "-"])
        assert rgba == b"".join(frames(clear=True))
        delays = run(["ffprobe", "-v", "error", "-f", "apng", "-show_entries",
                      "frame=duration_time", "-of", "csv=p=0", str(source)])
        assert [round(float(s) * 1000) for s in delays.splitlines()] == [60, 120, 40, 90]

    data = encoded["gif"]
    rgba = run(["magick", "gif:-", "-coalesce", "-depth", "8", "rgba:-"], data)
    # Some GIF decoders retain the prior RGB underneath a cleared pixel.
    visible = b"".join(rgba[i:i+4] if rgba[i+3] else bytes(4)
                       for i in range(0, len(rgba), 4))
    assert visible == b"".join(frames(clear=True))
    delays = run(["magick", "identify", "-format", "%T\n", "gif:-"], data)
    assert list(map(int, delays.splitlines())) == [6, 12, 4, 9]


def main():
    expected = packed(frames(), [100] * 4, 2)
    assert exchange("frames", GIF) == expected
    assert exchange("frames", APNG) == expected
    encoded = {"gif": exchange("animated-gif"), "apng": exchange("animated-png")}
    for data in encoded.values():
        assert exchange("frames", data) == packed(frames(clear=True), [60, 120, 40, 90], 2)
        assert exchange("rgba", data) == frames()[0]
    assert b"NETSCAPE2.0\x03\x01\x01\0\0" in encoded["gif"]
    assert b"acTL" + struct.pack(">II", 4, 2) in encoded["apng"]
    for depth in [1, 2, 4, 8]:
        for interlace in [False, True]:
            indexed(depth, interlace)
    if "--external" in sys.argv[2:]:
        external(encoded)


if __name__ == "__main__":
    main()
