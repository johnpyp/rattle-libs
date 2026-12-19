"""Regenerate the synthetic fixtures with python3 interop.py --generate.

Requires cjpeg/djpeg 3.2 for regeneration. The Bazel test needs neither.
"""

import base64
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys


def samples(width, height):
    return bytes(v for y in range(height) for x in range(width) for v in
                 ((3 * x + 7 * y) % 256, (x * x + 5 * y) % 256, (27 * x + 11 * y) % 256))


def generate():
    cases = {}
    w, h = 23, 19
    ppm = f"P6\n{w} {h}\n255\n".encode() + samples(w, h)
    for name, args in {
        "sequential": [],
        "optimized": ["-optimize", "-restart", "1B"],
        "progressive": ["-progressive", "-restart", "1"],
        "progressive-arithmetic": ["-progressive", "-arithmetic"],
        "arithmetic": ["-arithmetic", "-restart", "2B"],
        "gray": ["-grayscale", "-progressive"],
        "rgb": ["-rgb"],
        "lossless-gray": ["-grayscale", "-lossless", "5"],
        "lossless-rgb": ["-rgb", "-lossless", "1"],
        "lossless-delta": ["-rgb", "-lossless", "6,1", "-restart", "1"],
        "444": ["-sample", "1x1"],
        "422": ["-sample", "2x1"],
        "440": ["-sample", "1x2"],
        "411": ["-sample", "4x1"],
    }.items():
        image = subprocess.run(["cjpeg", "-quality", "91", *args], check=True, input=ppm, stdout=subprocess.PIPE).stdout
        expected = []
        for d in range(1, 9):
            scale = [] if name.startswith("lossless") else ["-scale", f"{d}/8"]
            result = subprocess.run(["djpeg", "-rgb", *scale], check=True, input=image, stdout=subprocess.PIPE).stdout
            kind, size, count, rgb = result.split(b"\n", 3)
            assert kind == b"P6" and count == b"255"
            expected.append(sha256(rgb).hexdigest())
        cases[name] = {"file": base64.b64encode(image).decode(), "expected": expected}
    Path(__file__).with_name("fixtures.json").write_text(json.dumps(cases, indent=2) + "\n")


def check():
    fixtures = json.loads(Path(sys.argv[2]).read_text())
    rgb = samples(23, 19)
    rgba = b"".join(rgb[i:i+3] + b"\xff" for i in range(0, len(rgb), 3))
    for layout, key in [("444", "444"), ("422", "422"), ("420", "sequential")]:
        for mode in ["baseline", "progressive"]:
            args = [sys.argv[1], "encode", "23", "19", layout, "91", mode]
            wire = subprocess.run(args, input=rgba, check=True, stdout=subprocess.PIPE).stdout
            if mode == "baseline":
                assert wire == base64.b64decode(fixtures[key]["file"]), layout
            else:
                assert b"\xff\xc2" in wire and wire.count(b"\xff\xda") == 4
                fixtures[f"encoded-{layout}"] = {
                    "file": base64.b64encode(wire).decode(),
                    "expected": fixtures[key]["expected"],
                }
    batch = bytearray()
    for case in fixtures.values():
        data = base64.b64decode(case["file"], validate=True)
        batch += len(data).to_bytes(4, "big") + data
    result = subprocess.run([sys.argv[1]], input=batch, check=True, stdout=subprocess.PIPE).stdout
    failures = []
    for name, case in fixtures.items():
        for d, expected in enumerate(case["expected"], 1):
            size = int.from_bytes(result[:4], "big")
            rgba, result = result[4:4 + size], result[4 + size:]
            assert len(rgba) == size
            assert all(a == 255 for a in rgba[3::4])
            rgb = bytes(v for i, v in enumerate(rgba) if i % 4 != 3)
            if sha256(rgb).hexdigest() != expected:
                failures.append((name, d, size))
    assert not result
    assert not failures, failures


if __name__ == "__main__":
    if sys.argv[1] == "--generate":
        generate()
    else:
        check()
