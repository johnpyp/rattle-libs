"""Run a single test program against Rust Jiff 1.1.1 and its Rattle port."""

import argparse
from collections import Counter
from itertools import zip_longest
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
VERSION = "1.1.1"


def prepare(project: Path) -> None:
    """Strip only the Rattle dialect marker from each Rust-compatible module."""
    (project / "src").mkdir()
    for source in sorted((HERE / "src").glob("*.rt")):
        header, _, body = source.read_text().partition("\n")
        if header != "#![dialect(Rust)]":
            raise ValueError(f"Missing dialect header in {source}")
        (project / "src" / source.with_suffix(".rs").name).write_text(body)
    (project / "Cargo.toml").write_text(f"""
[package]
name = "jiff_probe"
version = "0.0.0"
edition = "2024"

[dependencies]
rattle_datetime = {{ package = "jiff", version = "={VERSION}", features = ["static", "tzdb-bundle-always"] }}
jiff-tzdb = "=1.0.0"
""")


def compare(project: Path, args) -> int:
    cargo = ["cargo", "run", "--quiet"]
    if args.offline:
        cargo.append("--offline")
    env = os.environ.copy()
    env.setdefault("CARGO_BUILD_JOBS", "4")
    if args.all_dates:
        env["JIFF_PARITY_ALL_DATES"] = "1"

    failures = reference_count = actual_count = 0
    counts = Counter()
    # Each executable prints deterministic rows in the same order. Read the
    # pipes in lockstep to keep memory bounded even for a complete date sweep.
    with (
        subprocess.Popen(cargo, cwd=project, env=env, stdout=subprocess.PIPE) as reference,
        subprocess.Popen([args.probe], env=env, stdout=subprocess.PIPE) as actual,
    ):
        for index, (rust, rattle) in enumerate(zip_longest(reference.stdout, actual.stdout), 1):
            reference_count += rust is not None
            actual_count += rattle is not None
            label = (rust or rattle).partition(b" ")[0].decode()
            counts[label] += 1
            if rust != rattle:
                failures += 1
                if failures <= 15:
                    print(f"Line {index}\n  Rust   {rust!r}\n  Rattle {rattle!r}")
    for program in (reference, actual):
        if program.returncode:
            raise SystemExit(f"{program.args} exited with code {program.returncode}")

    for label, count in sorted(counts.items()):
        print(label, count)
    print(f"{reference_count} Rust rows, {actual_count} Rattle rows, {failures} differences")
    if args.all_dates and counts["calendar"] != 19_999 * 12:
        raise SystemExit("Missing calendar rows. Rebuild //lib/datetime/parity:probe.")
    return int(failures != 0 or not reference_count)


def main() -> int:
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--probe", type=Path, default=ROOT / "bazel-bin/lib/datetime/parity/probe")
    cli.add_argument("--offline", action="store_true", help="use only cached Cargo dependencies")
    cli.add_argument(
        "--all-dates", action="store_true", help="check every supported Gregorian date"
    )
    args = cli.parse_args()
    if not os.access(args.probe, os.X_OK):
        cli.error("Build //lib/datetime/parity:probe with Bazel first.")
    with TemporaryDirectory() as work:
        prepare(Path(work))
        return compare(Path(work), args)


if __name__ == "__main__":
    raise SystemExit(main())
