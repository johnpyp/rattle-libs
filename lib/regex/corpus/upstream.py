"""Run the pinned upstream regex corpus and integration tests with Rattle.

Pass a local copy of regex-1.13.2.crate. The archive must match Cargo's
published checksum. No test code is downloaded or installed by this script.
"""

import argparse
import hashlib
import io
from pathlib import Path
import re
import resource
import subprocess
import sys
import tarfile
from tempfile import TemporaryDirectory


VERSION = "1.13.2"
SHA256 = "9807af0e638c12e753aa1b4e601791bf2a8f71274023c8bbeec12fc149950857"
MODULES = ("misc", "regression", "regression_fuzz", "replace", "searcher")
DOCUMENTED = (
    "lib", "bytes", "builders",
    "regex/string", "regex/bytes", "regexset/string", "regexset/bytes",
)
PANICS = {
    "number": b"index out of bounds",
    "name": b"Unknown capture name",
    "regex_string_33": b"Invalid regex pattern",
    "regex_bytes_33": b"Invalid regex pattern",
}
PACKAGE = "rattle_regex_upstream"
ROOT = Path(__file__).resolve().parents[3]

BUILD = """load("@rattle//bazel:rules.bzl", "rattle_binary", "rattle_test")

rattle_binary(
    name = "probe",
    proved = False,
    deps = ["//lib/regex:rattle_regex", "@rattle//library/std"],
)
rattle_test(
    name = "api_test",
    crate = ":probe",
    size = "small",
    proved = False,
)
"""

# Run the tests marked should_panic in isolated processes.
PROBE = """
fn main(){
    match std::env::args().nth(1).as_deref(){
        Some("number") => misc::capture_index_panic_usize(),
        Some("name") => misc::capture_index_panic_name(),
        Some("regex_string_33") => docs::regex_string_33(),
        Some("regex_bytes_33") => docs::regex_bytes_33(),
        _ => {}
    }
}
"""


def translate(data: str) -> str:
    data = re.sub(r'^#\[cfg\(feature = "unicode(-perl)?"\)\]\n', "", data, flags=re.M)
    data = data.replace("#[test]\n#[should_panic]\nfn", "pub fn")
    data = data.replace("#[ignore]\n", "")  # include the large nested-repeat regression
    data = re.sub(r"(?<![a-z_])regex::", "rattle_regex::", data)
    data = data.replace("use std::str::pattern::{Pattern, Searcher};", "")
    data = data.replace("use std::str::pattern::SearchStep::", "use rattle_regex::SearchStep::")
    data = re.sub(r"&cap(s?)\[", r"cap\1[", data)  # the index already returns a reference
    return "#![dialect(Rust)]\n\n" + data


def doctests(module: str, text: str):
    """Turn every Rust code fence into a test. Preserve example assertions."""
    if module in ("lib", "bytes"):
        text = text.split("*/", 1)[0]  # crate and module documentation
    else:
        text = re.sub(r"^ */// ?", "", text, flags=re.M)
    fences = re.finditer(r"^```(.*)\n([\s\S]*?)^```\s*$", text, flags=re.M)
    for fence in fences:
        mode, snippet = fence.groups()
        if mode == "text":
            continue
        if mode not in ("", "rust", "should_panic", "ignore"):
            raise ValueError(f"Unexpected code fence {mode!r}")
        line = text[:fence.start()].count("\n") + 1
        name = module.replace("/", "_") + "_" + str(line)
        code = snippet.replace("regex::", "rattle_regex::")
        code = re.sub(r"&cap(s?)\[", r"cap\1[", code)
        code = code.replace("&re.captures(", "re.captures(")
        if mode == "ignore":
            # The nightly string Pattern example needs Rattle's context adapter.
            code = code.replace("(&re)", "(re.pattern(hay))")
        # The examples' 64-bit guards are specific to Rust's cfg! macro.
        code = re.sub(r"^# (?:#\[cfg|if !cfg).*?\n", "", code, flags=re.M)
        code = re.sub(r"^# ", "", code, flags=re.M)
        if "Ok::<(), Box" in code:
            code = (
                "fn run() -> Result<(), Box<dyn std::error::Error>> {\n"
                + code + "}\nrun().unwrap();"
            )
        if "fn main()" in code:
            code += "\nmain();"
        if mode == "should_panic":
            assert name in PANICS
            yield f"pub fn {name}() {{\n{code}\n}}"
        else:
            yield f"#[test]\nfn {name}() {{\n{code}\n}}"


def prepare(archive: Path, directory: Path) -> Path:
    contents = archive.read_bytes()
    if hashlib.sha256(contents).hexdigest() != SHA256:
        raise SystemExit(f"Expected the unmodified regex-{VERSION}.crate archive")
    package = directory / PACKAGE
    source = package / "src"
    source.mkdir(parents=True)
    (package / "BUILD.bazel").write_text(BUILD)
    mods = "\n".join(f"mod {module};" for module in (*MODULES, "docs"))
    (source / "main.rt").write_text(f"#![dialect(Rust)]\n{mods}\n{PROBE}")
    prefix = f"regex-{VERSION}/"
    with tarfile.open(fileobj=io.BytesIO(contents), mode="r:gz") as tar:
        license_text = tar.extractfile(prefix + "LICENSE-MIT").read()
        (package / "LICENSE-MIT").write_bytes(license_text)
        for module in MODULES:
            data = tar.extractfile(f"{prefix}tests/{module}.rs").read().decode()
            (source / f"{module}.rt").write_text(translate(data))
        examples = ["#![dialect(Rust)]"]
        for module in DOCUMENTED:
            data = tar.extractfile(f"{prefix}src/{module}.rs").read().decode()
            examples.extend(doctests(module, data))
        assert len(examples) == 243, "Expected 242 upstream documentation examples"
        (source / "docs.rt").write_text("\n".join(examples))
        for entry in tar:
            if entry.name.startswith(prefix + "testdata/") and entry.name.endswith(".toml"):
                target = directory / entry.name.removeprefix(prefix)
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(tar.extractfile(entry).read())
    return directory / "testdata"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--bazel", default="bazelisk")
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    with TemporaryDirectory(prefix="rattle-regex-") as temp:
        cases = prepare(args.archive, Path(temp))
        subprocess.run([
            args.bazel, "test", f"--jobs={args.jobs}", f"--local_resources=cpu={args.jobs}",
            f"--package_path=%workspace%:{temp}", f"//{PACKAGE}:all", "//lib/regex/corpus:check",
        ], cwd=ROOT, check=True)
        log = (ROOT / f"bazel-testlogs/{PACKAGE}/api_test/test.log").read_text()
        if "302 passed, 0 failed" not in log:
            raise SystemExit("Missing expected API test results")
        resource.setrlimit(resource.RLIMIT_CORE, (0, resource.getrlimit(resource.RLIMIT_CORE)[1]))
        for case, expected in PANICS.items():
            result = subprocess.run([ROOT / f"bazel-bin/{PACKAGE}/probe", case], capture_output=True)
            if result.returncode == 0 or expected not in result.stderr:
                raise SystemExit(f"The {case} test did not fail as expected")
        print("62 API tests, 240 doctests and 4 expected panic cases passed", flush=True)
        subprocess.run([sys.executable, "-B", "lib/regex/corpus/check.py", cases], cwd=ROOT, check=True)


if __name__ == "__main__":
    main()
