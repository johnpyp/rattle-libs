"""Compare warm search times after checking every file and count for equality.

Choose a stable source tree. Timings include process startup and reading stdout.
The two commands run one at a time, alternating which goes first.
"""

import argparse
from pathlib import Path
import shlex
from statistics import median
import subprocess
from tempfile import TemporaryDirectory
from time import perf_counter_ns

CASES = [
    ["--files"],
    ["--files", "-g", "*.rt"],
    ["-c", "Parser"],
    ["-c", "fn [a-z_]+"],
    ["-c", r"\bthe\b"],
    ["-c", "-i", "TODO"],
    ["-c", "__uncommon_search_term__"],
]


def normalize(data, counts):
    # --null keeps paths containing newlines intact. A count, when
    # requested, follows each path's NUL terminator and ends in LF.
    rows = []
    start = 0
    while start < len(data):
        end = data.index(b"\0", start) + 1
        if counts:
            end = data.index(b"\n", end) + 1
        rows.append(data[start:end])
        start = end
    return sorted(rows)


def measure(binary, args, flags, env):
    start = perf_counter_ns()
    result = subprocess.run(
        [binary, "--no-config", "--null", "--with-filename", *flags, "."],
        cwd=args.tree, env=env, stdin=subprocess.DEVNULL, capture_output=True, timeout=120,
    )
    elapsed = (perf_counter_ns() - start) / 1_000_000
    if result.returncode not in (0, 1) or result.stderr:
        raise SystemExit(f"{binary} {shlex.join(flags)} failed: {result.stderr[:512]!r}")
    return elapsed, (result.returncode, normalize(result.stdout, "-c" in flags))


def benchmark(args, home):
    env = {"HOME": home, "PATH": "/usr/bin:/bin", "LC_ALL": "C.UTF-8"}
    binaries = [args.candidate, args.reference]
    print(f"Median milliseconds from {args.samples} samples after one warmup")
    print("candidate  reference    paths  arguments")
    for case in CASES:
        flags = [f"-j{args.threads}", *case]
        _, expected = measure(args.reference, args, flags, env)
        _, received = measure(args.candidate, args, flags, env)
        if received != expected:
            raise SystemExit(f"Results differ for {shlex.join(flags)}")
        times = {binary: [] for binary in binaries}
        for _ in range(args.samples):
            for binary in binaries:
                elapsed, result = measure(binary, args, flags, env)
                if result != expected:
                    raise SystemExit(f"Results changed for {binary} {shlex.join(flags)}")
                times[binary].append(elapsed)
            binaries.reverse()
        print(f"{median(times[args.candidate]):9.2f}  {median(times[args.reference]):9.2f}  "
              f"{len(expected[1]):7d}  {shlex.join(flags)}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("reference", type=Path)
    parser.add_argument("tree", type=Path)
    parser.add_argument("--threads", type=int, default=1)
    parser.add_argument("--samples", type=int, default=3)
    args = parser.parse_args()
    args.candidate = args.candidate.resolve()
    args.reference = args.reference.resolve()
    if args.candidate.samefile(args.reference):
        parser.error("Choose distinct executables.")
    if not args.tree.is_dir() or args.threads < 1 or args.samples < 1:
        parser.error("Provide a directory and positive thread and sample counts.")
    with TemporaryDirectory(prefix="rg-timing-") as home:
        benchmark(args, home)


if __name__ == "__main__":
    main()
