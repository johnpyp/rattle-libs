"""Run Jiff's source documentation examples against Rust and Rattle.

    python3 lib/datetime/parity/examples.py --upstream /path/to/jiff --offline civil
    python3 lib/datetime/parity/examples.py --upstream /path/to/jiff fmt/strtime span
    python3 lib/datetime/parity/examples.py --upstream /path/to/jiff span.rs:545

Select source modules or subtrees under crates/jiff/src. Use a checkout you
trust, since this executes its code. Only inline Rust fences are considered.
Every runnable example executes its assertions on each implementation.
Printed output is compared except for examples using the current time.
"""

import argparse
import json
import os
from pathlib import Path
import re
import resource
import subprocess
from tempfile import TemporaryDirectory
import tomllib

ROOT = Path(__file__).resolve().parents[3]
VERSION = "1.1.1"


def examples(path):
    """Keep line numbers from both /// comments and /*! module docs */."""
    source = path.read_text()
    lines = [
        match[1] if (match := re.match(r"\s*//[/!] ?(.*)", line)) else ""
        for line in source.splitlines()
    ]
    for block in re.finditer(r"/\*!(.*?)\*/", source, re.S):
        start = source.count("\n", 0, block.start())
        body = block[1].split("\n")
        lines[start : start + len(body)] = body
    doc = "\n".join(lines)
    for block in re.finditer(r"^ *```([^\n]*)\n(.*?)^ *```", doc, re.M | re.S):
        tag, code = block.groups()
        reason = None
        if tag not in ("", "rust"):
            reason = f"fence marked {tag}"
        elif "defmt::" in code or "DefmtWrite" in code:
            reason = "depends on Rust defmt"
        elif "humantime::" in code:
            reason = "depends on Rust humantime"
        elif "serde_json::" in code:
            reason = "depends on Rust serde_json and derive macros"
        elif "Config<dyn Custom>" in code:
            reason = "uses Rust unsized struct coercion"
        yield doc.count("\n", 0, block.start()) + 1, code, reason


def program(cases, rust):
    # Rustdoc normally supplies a main per snippet. A shared dispatcher
    # compiles the entire selection once and isolates panics per invocation.
    error = "Box<dyn std::error::Error>" if rust else "jiff::Error"
    blocks = []
    calls = []
    for i, (label, code) in enumerate(cases):
        code = code.replace("# Ok::<(), Box<dyn std::error::Error>>(())", "")
        code = re.sub(r"^# ", "", code, flags=re.M)
        if "fn main()" in code:
            code += "\nmain()?;\n"
        blocks.append(f"// {label}\nfn case_{i}() -> Result<(), {error}> {{\n{code}\nOk(())\n}}\n")
        calls.append(f"        {i} => case_{i}(),")
    blocks.extend(
        [
            "fn main() {",
            "    let case: usize = std::env::args().nth(1).unwrap().parse().unwrap();",
            "    match case {",
            *calls,
            '        _ => panic!("unknown example"),',
            "    }.unwrap();",
            "}",
        ]
    )
    text = "\n".join(blocks) + "\n"
    if rust:
        return "#![allow(unused)]\n" + text
    # The hosted dialect exposes core formatting traits through std.
    return "#![dialect(Rust)]\nuse rattle_datetime as jiff;\n" + text.replace(
        "core::fmt::", "std::fmt::"
    )


def build(directory, upstream, cases, args):
    # Give concurrent invocations distinct Bazel output paths.
    package = directory / f"jiff_examples_{os.getpid()}"
    src = package / "src"
    src.mkdir(parents=True)
    (src / "main.rt").write_text(program(cases, rust=False))
    (package / "BUILD.bazel").write_text("""
load("@rattle//bazel:rules.bzl", "rattle_binary")
rattle_binary(
    name = "probe",
    proved = False,
    deps = ["//lib/datetime:rattle_datetime", "@rattle//library/std"],
)
""")
    jobs = args.jobs
    subprocess.run(
        [
            "bazelisk",
            "build",
            f"--jobs={jobs}",
            f"--local_resources=cpu={jobs}",
            f"--package_path=%workspace%:{directory}",
            f"//{package.name}:probe",
        ],
        cwd=ROOT,
        check=True,
    )
    rattle = ROOT / "bazel-bin" / package.name / "probe"

    (src / "main.rs").write_text(program(cases, rust=True))
    features = ["static"] if any("tz::get!(" in code for _, code in cases) else []
    (package / "Cargo.toml").write_text(f"""
[package]
name = "jiff_examples"
version = "0.0.0"
edition = "2024"

[dependencies]
jiff = {{ path = {json.dumps(str(upstream))}, version = "={VERSION}", features = {json.dumps(features)} }}
""")
    cargo = [
        "cargo",
        "build",
        "--quiet",
        f"--jobs={jobs}",
        "--target-dir",
        str(directory / "target"),
    ]
    if args.offline:
        cargo.append("--offline")
    subprocess.run(cargo, cwd=package, check=True)
    return directory / "target/debug/jiff_examples", rattle


def main():
    cli = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    cli.add_argument("--upstream", required=True, type=Path, help="Jiff 1.1.1 workspace or crate")
    cli.add_argument("--offline", action="store_true", help="use Cargo's offline mode")
    cli.add_argument("--jobs", type=int, default=6, help="parallel build jobs")
    cli.add_argument(
        "--list", action="store_true", help="show example locations without running code"
    )
    cli.add_argument("modules", nargs="*", help="e.g. civil, civil/date, fmt::temporal")
    args = cli.parse_args()
    upstream = args.upstream.resolve()
    if (upstream / "crates/jiff").is_dir():
        upstream /= "crates/jiff"
    manifest = upstream / "Cargo.toml"
    package = tomllib.loads(manifest.read_text()).get("package", {}) if manifest.is_file() else {}
    if package.get("name") != "jiff" or package.get("version") != VERSION:
        cli.error(f"--upstream must point to Jiff {VERSION}")

    base = upstream / "src"
    modules = [m.replace("::", "/").rstrip("/") for m in args.modules]
    matched = set()
    cases = []
    skipped = 0
    for path in sorted(base.rglob("*.rs")):
        file = path.relative_to(base)
        keys = {str(file), str(file.with_suffix("")), *(str(p) for p in file.parents)}
        for line, code, reason in examples(path):
            label = f"{file}:{line}"
            choices = set(modules) & (keys | {label})
            if modules and not choices:
                continue
            matched.update(choices)
            if reason:
                skipped += 1
                print(f"skip {label} ({reason})")
            else:
                cases.append((label, code))
                if args.list:
                    print(label)
    for missing in set(modules) - matched:
        cli.error(f"no examples for {missing}")
    if args.list:
        print(f"{len(cases)} runnable, {skipped} excluded")
        return 0
    if not cases:
        cli.error("no runnable examples selected")

    failures = 0
    with TemporaryDirectory() as work:
        rust, rattle = build(Path(work), upstream, cases, args)
        # Rattle aborts on a failed assertion. Avoid creating a core per failure.
        resource.setrlimit(resource.RLIMIT_CORE, (0, resource.getrlimit(resource.RLIMIT_CORE)[1]))
        for i, (label, code) in enumerate(cases):
            left, right = [
                subprocess.run([exe, str(i)], cwd=work, capture_output=True)
                for exe in (rust, rattle)
            ]
            if left.returncode or right.returncode:
                print(f"failed {label}")
                for name, result in [("Rust", left), ("Rattle", right)]:
                    if result.returncode:
                        print(
                            name, result.returncode, result.stderr.decode(errors="replace").strip()
                        )
            elif left.stdout != right.stdout and "::now()" not in code:
                print(f"output differs {label}\n  Rust {left.stdout!r}\n  Rattle {right.stdout!r}")
            else:
                continue
            failures += 1
    print(f"{len(cases)} examples, {failures} failures, {skipped} excluded")
    return int(bool(failures))


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except subprocess.CalledProcessError as error:
        raise SystemExit(error.returncode) from None
