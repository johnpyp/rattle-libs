#!/usr/bin/env python3
"""Compile globset 0.4.22's public Unix tests as an external Rattle consumer.

Supply an unmodified ripgrep 16.0.0 checkout. Inputs are pinned before
translation and the generated test package lives in a temporary directory.
"""

import argparse
import hashlib
import re
import subprocess
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
SOURCES = {
    "lib": "24b1eef224b06c5016c098cc6df83e376c3d44c5cebfe577d01c7cd16517e8ed",
    "glob": "fd3b80f30a390917236ffbe410f19b9e6bb7e2f5f1c10c3f8c088a8f683b7d28",
}
BUILD = """\
load("@rattle//bazel:rules.bzl", "rattle_library", "rattle_test")
rattle_library(
    name = "glob_upstream",
    deps = ["//lib/glob:rattle_glob", "@rattle//library/std"],
    proved = False,
)
rattle_test(name = "suite", crate = ":glob_upstream", proved = False, size = "small")
"""


def translate(source: Path, name: str) -> str:
    data = (source / f"{name}.rs").read_bytes()
    if hashlib.sha256(data).hexdigest() != SOURCES[name]:
        raise ValueError(f"expected ripgrep 16.0.0's {name}.rs")
    code = data.decode().rsplit("\nmod tests {\n", 1)[1].rstrip()[:-1]
    if name == "glob":
        # Drop private token and Rust optimizer inspection. Keep syntax errors,
        # regex export, options, depth checks and all public matching assertions.
        code = code.replace("    use super::Token::*;\n", "")
        code = code.replace(
            "use super::{Glob, GlobBuilder, Token};", "use rattle_glob::{Glob, GlobBuilder};"
        )
        code = (
            code[: code.index("    macro_rules! syntax {")]
            + code[code.index("    macro_rules! syntaxerr {") :]
        )
        code = (
            code[: code.index("    fn s(string:")]
            + code[code.index("    syntaxerr!(err_unclosed1") :]
        )
        code = (
            code[: code.index("    macro_rules! extract {")]
            + code[code.index("    #[test]\n    fn class_literal_separator()") :]
        )
        # The Rattle Glob is itself compiled. Check it beside matcher and set.
        code = code.replace("pat.compile_strategic_matcher()", "pat.clone()")
        code = code.replace("    #[cfg(unix)]\n", "")
        code = re.sub(r"    #\[cfg\(not\(unix\)\)\]\n    [^\n]+", "", code)
        code = re.sub(r"\bmatches!", "assert_matches!", code)
        code = code.replace("macro_rules! matches ", "macro_rules! assert_matches ")
    else:
        code = code.replace("use crate::glob::", "use rattle_glob::")
        code = code.replace("use super::", "use rattle_glob::")
    return "#![dialect(Rust)]\n// ripgrep 16.0.0, MIT license\n" + code


def run(source: Path, work: Path) -> None:
    package = work / "glob_upstream"
    tests = package / "src/tests"
    tests.mkdir(parents=True)
    (package / "BUILD.bazel").write_text(BUILD)
    (package / "src/lib.rt").write_text(
        "#![dialect(Rust)]\npub use rattle_glob::*;\n#[cfg(test)] mod tests;\n"
    )
    (package / "src/tests.rt").write_text("#![dialect(Rust)]\nmod glob;\nmod set;\n")
    (tests / "set.rt").write_text(translate(source, "lib"))
    (tests / "glob.rt").write_text(translate(source, "glob"))
    subprocess.run(
        [
            "bazelisk",
            "test",
            "--jobs=6",
            "--local_resources=cpu=6",
            "--nocache_test_results",
            "--test_output=errors",
            f"--package_path=%workspace%:{work}",
            "//glob_upstream:suite",
        ],
        cwd=REPO,
        check=True,
    )
    log = (REPO / "bazel-testlogs/glob_upstream/suite/test.log").read_text()
    if "252 passed, 0 failed" not in log:
        raise RuntimeError(f"unexpected test count\n{log}")
    print("252 upstream globset tests passed")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help="Path to the ripgrep 16.0.0 tree")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="glob-") as tmp:
        run(args.checkout / "crates/globset/src", Path(tmp))
