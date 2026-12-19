"""Run both probes sequentially and compare each complete result."""

from itertools import zip_longest
import subprocess
import sys
import tempfile


def run(binary, output):
    print(f"Measuring {binary}", flush=True)
    subprocess.run([binary], check=True, stdout=output, timeout=50)
    output.seek(0)


def compare(original, port):
    with tempfile.TemporaryFile() as reference, tempfile.TemporaryFile() as actual:
        run(original, reference)
        run(port, actual)
        counts = {"scan": 0, "live": 0, "edit": 0}
        for i, (a, b) in enumerate(zip_longest(reference, actual, fillvalue=b""), 1):
            if a != b:
                raise AssertionError(f"Mismatch at row {i}\nRune {a[:400]!r}\nRattle {b[:400]!r}")
            kind = a.split(b" ", 1)[0].decode()
            if kind in counts:
                counts[kind] += 1
        if counts != {"scan": 14100, "live": 4700, "edit": 4700}:
            raise AssertionError(f"Incomplete comparison {counts}")
        print("Exact matches", counts)


if __name__ == "__main__":
    compare(*sys.argv[1:])
