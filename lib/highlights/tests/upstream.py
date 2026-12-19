"""Compare the native library to the pinned Rune checkout in a temporary package."""

import argparse
from hashlib import sha256
from pathlib import Path
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
REVISION = "95bb1eb0bae3ac0a7509dfbf0d1b6a6fb5253415"
SOURCE_DIGEST = "003e68ef79f748e870b9532c638b2de555b7a5262e8ed1108a85687f3a03984a"


def sources(checkout):
    """Copy only the three upstream crates' build inputs, with paths in the digest."""
    crates = checkout / "crates"
    inputs = {"gauge.rs": (crates / "procwatch/src/gauge.rs").read_bytes()}
    for name, package in [("reference", "rune-highlights"), ("unicode", "rune-unicode")]:
        root = crates / package / "src"
        for file in root.rglob("*.rs"):
            if file.name.endswith("_tests.rs") or file.name in ("tests.rs", "bridge.rs", "wasm_host.rs"):
                continue
            inputs[f"{name}/{file.relative_to(root)}"] = file.read_bytes()
    include = "generated_highlights.rs.inc"
    inputs[f"reference/{include}"] = (crates / "rune-highlights/src" / include).read_bytes()
    digest = sha256()
    for name, body in sorted(inputs.items()):
        digest.update(name.encode("utf-8") + b"\0")
        digest.update(sha256(body).digest())
    if digest.hexdigest() != SOURCE_DIGEST:
        raise ValueError(f"Expected unmodified Rune {REVISION}, got source digest {digest.hexdigest()}")
    return inputs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help=f"local anomalyco/rune checkout at {REVISION}")
    inputs = sources(parser.parse_args().checkout)
    driver = (HERE / "compare.rt").read_text()
    inputs["main.rt"] = driver.encode()
    inputs["main.rs"] = driver.removeprefix("#![dialect(Rust)]\n").replace(
        "use rattle_highlights::*;", "use rune_highlights::*;"
    ).encode()
    inputs["BUILD.bazel"] = (HERE / "overlay.bazel").read_bytes()
    inputs["oracle.py"] = (HERE / "oracle.py").read_bytes()
    with tempfile.TemporaryDirectory(prefix="highlights-") as scratch:
        for name, contents in inputs.items():
            dest = Path(scratch) / "highlights_reference" / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(contents)
        subprocess.run(
            ["bazelisk", "test", f"--package_path=%workspace%:{scratch}",
             "//highlights_reference:oracle", "--nocache_test_results", "--test_output=all"],
            cwd=ROOT,
            check=True,
        )


if __name__ == "__main__":
    main()
