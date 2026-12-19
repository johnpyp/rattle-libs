"""Check the official vectors offline or compare a shared consumer with upstream."""

import argparse
import json
import os
from pathlib import Path
import random
import struct
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
MODES = ("hash", "keyed_hash", "derive_key")


def packet(data, step, offset, width, key, context):
    header = struct.pack("<IIQI32sI", len(data), step, offset, width, key, len(context))
    return header + context + data


def run(executable, records):
    return subprocess.check_output([executable], input=b"".join(records), timeout=90)


def vectors(executable, path):
    suite = json.loads(path.read_bytes())
    key = suite["key"].encode()
    context = suite["context_string"].encode()
    records, answers = [], []
    for case in suite["cases"]:
        length = case["input_len"]
        data = (bytes(range(251)) * (length // 251 + 1))[:length]
        for stride in [1, 63, 64, 65, 1024, 1025]:
            records.append(packet(data, stride, 0, 131, key, context))
            for mode in MODES:
                expected = bytes.fromhex(case[mode])
                answers.append((length, stride, mode, expected[:32] + expected))
    result = run(executable, records)
    index = 0
    for length, stride, mode, expected in answers:
        assert result[index:index + len(expected)] == expected, (length, stride, mode)
        index += len(expected)
    assert index == len(result) and len(suite["cases"]) == 35
    print(f"{len(answers)} official mode and fragmentation checks passed")


def reference(directory, offline):
    (directory / "src").mkdir()
    dialect, _, body = (HERE / "probe.rt").read_text().partition("\n")
    assert dialect == "#![dialect(Rust)]"
    (directory / "src/main.rs").write_text(body)
    (directory / "Cargo.toml").write_text("""
[package]
name = "blake3-interoperability"
version = "0.0.0"
edition = "2024"
publish = false

[dependencies]
rattle_blake3 = { package = "blake3", version = "=1.8.9", features = [
    "pure", "no_sse2", "no_sse41", "no_avx2", "no_avx512", "no_neon",
] }
""")
    cmd = ["cargo", "build", "--release", "--quiet"]
    if offline:
        cmd.append("--offline")
    env = os.environ.copy()
    env.setdefault("CARGO_BUILD_JOBS", "4")
    env["CARGO_TARGET_DIR"] = str(directory / "target")
    subprocess.run(cmd, cwd=directory, env=env, check=True)
    return directory / "target/release/blake3-interoperability"


def differential(executable, upstream):
    rng = random.Random(0xB1A3)
    lengths = [0, 1, 63, 64, 65]
    for chunks in [1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 32, 33, 127, 256, 1024]:
        lengths.extend([chunks * 1024 + delta for delta in (-1, 0, 1)])
    lengths.extend(rng.randrange(65537) for _ in range(400))
    for batch in range(0, len(lengths), 64):
        records, answers = [], []
        for length in lengths[batch:batch + 64]:
            data = rng.randbytes(length)
            key = rng.randbytes(32)
            context = f"Rattle interoperability 🦊 {rng.getrandbits(64)}".encode()
            step = rng.choice([1, 7, 63, 64, 65, 1023, 1024, 1025, 8191, 65536])
            width = rng.choice([0, 1, 32, 63, 64, 65, 131, 4097])
            start = rng.choice([0, 63, 64, 65, 1 << 38, rng.getrandbits(63), (1 << 64) - 1 - width])
            records.append(packet(data, step, start, width, key, context))
            answers.extend((length, step, mode, start, width) for mode in MODES)
        actual, expected = run(executable, records), run(upstream, records)
        index = 0
        for case in answers:
            end = index + 32 + case[-1]
            assert actual[index:end] == expected[index:end], case
            index = end
        assert len(actual) == len(expected) == index
    print(f"{len(lengths)*len(MODES)} differential mode and XOF checks passed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("probe", type=Path)
    parser.add_argument("--vectors", type=Path, default=HERE.parent / "tests/test_vectors.json")
    parser.add_argument("--differential", action="store_true")
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    vectors(args.probe, args.vectors)
    if args.differential:
        with TemporaryDirectory() as directory:
            binary = reference(Path(directory), args.offline)
            differential(args.probe, binary)


if __name__ == "__main__":
    main()
