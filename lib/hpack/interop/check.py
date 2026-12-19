# /// script
# requires-python = ">=3.10"
# dependencies = ["hpack==4.2.0"]
# ///
"""Test both directions with Python hpack and optional http2jp stories."""

import json
import random
import subprocess
import sys
from pathlib import Path

import hpack


def check(probe, cases):
    lines = "".join(f"{size} {wire.hex()}\n" for size, wire, _ in cases)
    result = subprocess.check_output([probe], text=True, input=lines, timeout=30)
    decoder = hpack.Decoder(max_header_list_size=1 << 20)
    for i, ((size, _, expected), row) in enumerate(zip(cases, result.splitlines(), strict=True)):
        wire, *fields = row.split(" ")
        actual = [tuple(map(bytes.fromhex, f[1:].split(":"))) for f in fields]
        assert actual == [field[:2] for field in expected], i
        sensitive = [f[0] == "!" for f in fields]
        if expected and len(expected[0]) == 3:
            assert sensitive == [field[2] for field in expected], i
        decoder.max_allowed_table_size = size
        decoded = decoder.decode(bytes.fromhex(wire), raw=True)
        assert decoded == actual, i
        assert [not h.indexable for h in decoded] == sensitive, i


def generated(seed):
    rng = random.Random(seed)
    encoder = hpack.Encoder()
    for i in range(256):
        if i % 8 == 0:
            encoder.header_table_size = rng.choice([0, 31, 64, 127, 256, 4096, 8192])
        headers = []
        for _ in range(rng.randrange(12)):
            if rng.randrange(8) == 0:
                headers.append((b"x-private", rng.randbytes(32), True))
            else:
                name = rng.choice([b":path", b"accept", b"x", b"", rng.randbytes(20)])
                value = rng.choice([b"", b"index", b"/", b"a" * 150, rng.randbytes(rng.randrange(300))])
                headers.append((name, value, False))
        wire = encoder.encode(headers, huffman=bool(i % 2))
        yield encoder.header_table_size, wire, headers


def published(path):
    size = 4096
    for case in json.loads(path.read_text())["cases"]:
        if case.get("header_table_size") is not None:
            size = case["header_table_size"]
        headers = [(k.encode(), v.encode()) for field in case["headers"] for k, v in field.items()]
        yield size, bytes.fromhex(case["wire"]), headers


if __name__ == "__main__":
    probe = sys.argv[1]
    for seed in range(16):
        check(probe, list(generated(seed)))
    print("Passed 4096 Python hpack blocks in both directions.")
    if len(sys.argv) > 2:
        stories = blocks = 0
        for path in sorted(Path(sys.argv[2]).glob("*/story_*.json")):
            if path.parent.name == "raw-data":
                continue
            cases = list(published(path))
            try:
                check(probe, cases)
            except Exception as exc:
                raise RuntimeError(path) from exc
            stories += 1
            blocks += len(cases)
        assert stories, "No encoded http2jp stories found"
        print(f"Passed {blocks} blocks across {stories} published stories.")
