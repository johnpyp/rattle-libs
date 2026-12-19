#!/usr/bin/env python3
"""Run ignore 0.4.35's Unix public behavior tests against the Rattle library.

Use an unmodified ripgrep 16.0.0 checkout. All translated test sources are
temporary. The production library does not depend on Python, Rust or ripgrep.
"""

import argparse
import hashlib
import re
import subprocess
import tempfile
from pathlib import Path

LIB = Path(__file__).resolve().parents[1]
REPO = LIB.parents[1]
SOURCES = {
    "walk": "794d20c56490dffa64bcd56cc0c1ed66131d68cd7ec5e5b70a3c527564697931",
    "incremental": "3bb42c7cf274e75205cb520758c10a0a4b6b85ea26c458ea90ce4b59414c3f4b",
    "types": "d058f7a2987e81299b8f0c5dc3a8af0989959fd7aca2cc91b102689b6a7039bf",
    "gitignore": "37abef19981c6d38352f3e8ab7216ab3f51c3b71bbf219816cbf3d33e1ce4668",
    "overrides": "0331ea712a8c9a3610af0be3ab9b81919708608522da3cc1f63019dd431fae96",
}
BUILD = """\
load("@rattle//bazel:rules.bzl", "rattle_library", "rattle_test")
rattle_library(
    name = "ignore_upstream",
    deps = ["//lib/ignore:rattle_ignore", "@rattle//library/std"],
    proved = False,
)
rattle_test(name = "suite", crate = ":ignore_upstream", proved = False, size = "small")
"""


def translate(source: Path, name: str) -> str:
    data = (source / f"{name}.rs").read_bytes()
    if hashlib.sha256(data).hexdigest() != SOURCES[name]:
        raise ValueError(f"expected ripgrep 16.0.0's {name}.rs")
    code = data.decode().rsplit("\nmod tests {\n", 1)[1].rstrip()[:-1]
    module = "" if name == "walk" else f"{name}::"
    code = code.replace("AsRef<Path>", "std::fs::AsPath")
    code = code.replace("use super::{", "use rattle_ignore::" + module + "{")
    code = code.replace("use super::TypesBuilder;", "use rattle_ignore::types::TypesBuilder;")
    # Retain all behavior assertions, omitting inspections of Rust cache internals.
    code = code.replace("use super::CachedDir;", "")
    code = re.sub(r"assert!\(matches!\(\s*m\.dirs.*?\)\);", "", code, flags=re.S)
    if name == "gitignore":
        # Eight private gitconfig helper tests have native counterparts.
        start = code.index("    #[test]\n    fn parse_excludes_file1()")
        end = code.index("    #[test]\n    fn regression_106()")
        code = code[:start] + code[end:]
    if name == "walk":
        # Exclude one private regular-file/pipe helper. Use the Unix path branch.
        code = code.split("    #[test]\n    fn regular_file_excludes_pipes")[0]
        code = code.replace(
            'if cfg!(windows) { unix.replace("\\\\", "/") } else { unix.to_string() }',
            "unix.to_string()",
        )
        code = code.replace(
            "use super::device_num;",
            """fn device_num(path:impl std::fs::AsPath)->std::io::Result<u64>{
                use std::os::unix::fs::MetadataExt;
                Ok(std::fs::metadata(path)?.dev())
            }""",
        )
    code = re.sub(r'#\[cfg\((?:unix|not\(windows\)|target_os = "linux")\)\]', "", code)
    code = code.replace("#[cfg(any(unix, windows))]", "")
    return "#![dialect(Rust)]\n// ripgrep 16.0.0, MIT license\n" + code


def run(source: Path, work: Path) -> None:
    package = work / "ignore_upstream"
    tests = package / "src/tests"
    tests.mkdir(parents=True)
    (package / "BUILD.bazel").write_text(BUILD)
    (package / "src/lib.rt").write_text(
        "#![dialect(Rust)]\npub use rattle_ignore::*;\n#[cfg(test)] mod tests;\n"
    )
    harness = (LIB / "src/tests/fixture.rt").read_text()
    for name in SOURCES:
        (tests / f"{name}.rt").write_text(translate(source, name))
        harness += f"\nmod {name};\n"
    (package / "src/tests.rt").write_text(harness)
    subprocess.run(
        [
            "bazelisk",
            "test",
            "--jobs=6",
            "--local_resources=cpu=6",
            "--nocache_test_results",
            "--test_output=errors",
            f"--package_path=%workspace%:{work}",
            "//ignore_upstream:suite",
        ],
        cwd=REPO,
        check=True,
    )
    log = (REPO / "bazel-testlogs/ignore_upstream/suite/test.log").read_text()
    if "175 passed, 0 failed" not in log:
        raise RuntimeError(f"unexpected test count\n{log}")
    print("175 upstream ignore tests passed")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help="Path to the ripgrep 16.0.0 tree")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="ignore-") as tmp:
        run(args.checkout / "crates/ignore/src", Path(tmp))
