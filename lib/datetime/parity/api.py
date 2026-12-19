"""Compile Rust and Rattle consumers from the same all-feature Jiff rustdoc JSON.

The generated functions type-check one concrete call per public callable,
including its result and const context. Trait assertions check associated
types. This exercise complements the runtime corpus in compare.py.
"""

import argparse
from collections import Counter
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/parity"))
from rust_api import public_items

VERSION = "1.1.1"
CUSTOM = "jiff::fmt::strtime::DefaultCustom"
RECEIVERS = {
    "jiff::fmt::Write": "String",
    "jiff::ToSpan": "i64",
    "jiff::fmt::strtime::Custom": CUSTOM,
}
EXCLUDED = {"StructuralPartialEq", "Arbitrary", "Format"}
EXTERNAL = {
    "Duration": "std::time::Duration",
    "SystemTime": "std::time::SystemTime",
    "alloc::string::String": "String",
    "alloc::vec::Vec": "Vec",
    "Debug": "std::fmt::Debug",
    "Display": "std::fmt::Display",
    "Error": "std::error::Error",
    "FromStr": "std::str::FromStr",
    "FusedIterator": "std::iter::FusedIterator",
    "Hash": "std::hash::Hash",
    "Ordering": "std::cmp::Ordering",
    "Sum": "std::iter::Sum",
    "Write": "std::fmt::Write",
}
for operation in (
    "Add",
    "Sub",
    "Mul",
    "Div",
    "Neg",
    "AddAssign",
    "SubAssign",
    "MulAssign",
    "DivAssign",
):
    EXTERNAL[operation] = f"std::ops::{operation}"


def arguments(path):
    return (path.get("args") or {}).get("angle_bracketed", {}).get("args", [])


class Types:
    """Render one signature with explicit lifetimes and representative inputs."""

    def __init__(self, names, rattle, *, io_writer=False):
        self.names = names
        self.rattle = rattle
        self.generic = {"C": CUSTOM, "W": "Vec<u8>" if io_writer else "String"}

    def owner(self, node):
        name = self.names[node["id"]]
        if name in RECEIVERS:
            return RECEIVERS[name]
        params = next(iter(node["inner"].values()))["generics"]["params"]
        args = ["'static" if "lifetime" in p["kind"] else self.generic[p["name"]] for p in params]
        return name + ("<" + ", ".join(args) + ">" if args else "")

    def bound(self, bounds):
        for bound in bounds:
            if "trait_bound" not in bound:
                continue
            trait = bound["trait_bound"]["trait"]
            match trait["path"]:
                case "Into":
                    return self.render(arguments(trait)[0]["type"])
                case "AsRef" | "Write":
                    return "String"
                case "FnMut":
                    return "fn(jiff::tz::Offset, jiff::tz::Offset) -> bool"
                case "Custom":
                    return CUSTOM
                case "serde_core::Serializer":
                    return "S"
                case "serde_core::Deserializer":
                    return "D"
        raise ValueError(f"Add a concrete input for bound {bounds}")

    def path(self, path):
        if path["id"] in self.names:
            name = self.names[path["id"]]
        else:
            raw = path["path"]
            name = EXTERNAL.get(raw, raw.replace("core::", "std::"))
        if name in ("Serialize", "Deserialize"):
            if self.rattle:
                return f"rattle_serde::{name}"
            return (
                "serde_core::Serialize"
                if name == "Serialize"
                else "serde_core::Deserialize<'static>"
            )
        args = [self.render(a["type"]) if "type" in a else "'static" for a in arguments(path)]
        return name + ("<" + ", ".join(args) + ">" if args else "")

    def render(self, node):
        kind, data = next(iter(node.items()))
        match kind:
            case "primitive":
                return data
            case "generic":
                return self.generic[data]
            case "borrowed_ref":
                prefix = "&'static mut " if data["is_mutable"] else "&'static "
                return prefix + self.render(data["type"])
            case "slice":
                return "[" + self.render(data) + "]"
            case "tuple":
                return "(" + ", ".join(map(self.render, data)) + ")"
            case "resolved_path":
                return self.path(data)
            case "qualified_path":
                if self.rattle:
                    return {"Ok": "S::Output", "Error": "rattle_serde::Error"}[data["name"]]
                return self.render(data["self_type"]) + "::" + data["name"]
            case "dyn_trait":
                trait = self.path(data["traits"][0]["trait"])
                if self.rattle and trait == "jiff::fmt::strtime::Custom":
                    return CUSTOM
                return "dyn " + trait
            case "impl_trait":
                return self.bound(data)
        raise ValueError(f"Unsupported type {node}")

    def call(self, name, function):
        generic = ""
        spec = function["generics"]
        for param in spec["params"]:
            info = param["kind"].get("type")
            if info and not info["is_synthetic"]:
                bounds = info["bounds"] or spec["where_predicates"][0]["bound_predicate"]["bounds"]
                self.generic[param["name"]] = self.bound(bounds)
        sig = function["sig"]
        args = [self.render(t) for _, t in sig["inputs"]]
        result = self.render(sig["output"]) if sig["output"] else "()"
        if name.startswith("jiff::fmt::serde::"):
            if self.rattle:
                name = name.replace("jiff::fmt::serde::", "rattle_datetime_serde::", 1)
            if name.endswith("deserialize"):
                if self.rattle:
                    args = ["&D"]
                    generic = "<D: rattle_serde::Deserializer>"
                else:
                    generic = "<D: serde_core::Deserializer<'static>>"
            else:
                generic = (
                    "<S: rattle_serde::Serializer>"
                    if self.rattle
                    else "<S: serde_core::Serializer>"
                )
        params = ", ".join(f"p{i}: {arg}" for i, arg in enumerate(args))
        values = ", ".join(f"p{i}" for i in range(len(args)))
        call = f"{name}({values})"
        if function["header"]["is_unsafe"]:
            call = f"unsafe {{ {call} }}"
        prefix = "const " if function["header"]["is_const"] else ""
        ident = name.replace("::", "_")
        return f"{prefix}fn call_{ident}{generic}({params}) -> {result} {{ {call} }}"


def consumer(doc, rattle):
    index = {int(k): v for k, v in doc["index"].items()}
    public = list(public_items(doc))
    names = {v["id"]: name for name, _, owner, v in public if owner is None}
    counts = Counter()
    if rattle:
        lines = [
            "#![dialect(Rust)]",
            "use rattle_datetime as jiff;",
            "use rattle_datetime_serde::{AsDate, AsDateTime, AsISOWeekDate, AsOffset, "
            "AsSignedDuration, AsSpan, AsTime, AsTimeZone, AsTimestamp, AsZonedDateTime};",
        ]
    else:
        lines = ["#![allow(dead_code, non_snake_case, non_upper_case_globals)]"]
    for name, kind, owner, node in sorted(public, key=lambda item: item[0]):
        counts[kind] += 1
        ident = name.replace("::", "_")
        types = Types(names, rattle, io_writer="StdIoWrite" in name)
        if owner:
            types.generic["Self"] = types.owner(owner)
        match kind:
            case "struct" | "enum":
                lines.append(f"fn type_{ident}(_: {types.owner(node)}) {{}}")
                shape = node["inner"][kind]["kind"] if kind == "struct" else None
                if isinstance(shape, dict) and "tuple" in shape and all(shape["tuple"]):
                    (field,) = shape["tuple"]
                    payload = types.render(index[field]["inner"]["struct_field"])
                    if rattle and name == "jiff::fmt::DefmtWrite":
                        payload = "&'static mut (dyn FnMut(&str) + Send + Sync)"
                    lines.append(f"fn field_{ident}(v: {payload}) -> {payload} {{ {name}(v).0 }}")
                    counts["tuple field"] += 1
            case "variant":
                shape = node["inner"]["variant"]["kind"]
                fields = []
                if shape != "plain":
                    ids = shape["tuple"] if "tuple" in shape else shape["struct"]["fields"]
                    fields = [index[i] for i in ids]
                args = [
                    f"p{i}: " + types.render(f["inner"]["struct_field"])
                    for i, f in enumerate(fields)
                ]
                expr = name
                if "tuple" in shape:
                    expr += "(" + ", ".join(f"p{i}" for i in range(len(fields))) + ")"
                elif "struct" in shape:
                    expr += (
                        " { " + ", ".join(f"{f['name']}: p{i}" for i, f in enumerate(fields)) + " }"
                    )
                lines.append(
                    f"fn case_{ident}({', '.join(args)}) -> {types.owner(owner)} {{ {expr} }}"
                )
            case "assoc_const":
                lines.append(f"const {ident}: {types.owner(owner)} = {name};")
            case "function" | "trait_item":
                lines.append(types.call(name, node["inner"]["function"]))
            case "trait":
                # Every trait member is independently checked above.
                continue
            case _:
                raise ValueError(f"Unsupported API entry {name}")

    # The crate index also includes Jiff trait implementations on foreign
    # types, e.g. ToSpan for i64. These do not belong to an exported struct.
    checks = []
    for ident, node in sorted(index.items()):
        impl = node["inner"].get("impl")
        if node["crate_id"] != index[doc["root"]]["crate_id"] or not impl or not impl["trait"]:
            continue
        raw = impl["trait"]["path"]
        if impl["blanket_impl"] or impl["is_negative"]:
            continue
        if impl["is_synthetic"] and raw not in ("Send", "Sync", "Unpin"):
            continue
        if raw in EXCLUDED:
            counts[f"excluded {raw}"] += 1
            continue
        target_id = impl["for"].get("resolved_path", {}).get("id")
        types = Types(names, rattle, io_writer=names.get(target_id) == "jiff::fmt::StdIoWrite")
        target = types.render(impl["for"])
        types.generic["Self"] = target
        trait = types.path(impl["trait"])
        for child_id in impl["items"]:
            child = index[child_id]
            if "assoc_type" in child["inner"]:
                output = types.render(child["inner"]["assoc_type"]["type"])
                trait = trait[:-1] + ", " if trait.endswith(">") else trait + "<"
                trait += f"{child['name']} = {output}>"
                counts["associated type"] += 1
        lines.append(f"fn bound_{ident}<T: {trait}>() {{}}")
        checks.append(f"    bound_{ident}::<{target}>();")
        counts["auto trait" if impl["is_synthetic"] else "trait obligation"] += 1
    return "\n".join(lines + ["fn main() {", *checks, "}", ""]), counts


def compile_rattle(work, source, failure=None):
    package = work / "jiff_consumer"
    (package / "src").mkdir(parents=True, exist_ok=True)
    (package / "src/main.rt").write_text(source)
    (package / "BUILD.bazel").write_text("""
load("@rattle//bazel:rules.bzl", "rattle_binary")
rattle_binary(
    name = "probe",
    proved = False,
    deps = [
        "//lib/datetime:rattle_datetime",
        "//lib/datetime/serde:rattle_datetime_serde",
        "//lib/serde:rattle_serde",
        "@rattle//library/std",
    ],
)
""")
    command = [
        "bazelisk",
        "build",
        f"--package_path=%workspace%:{work}",
        "//jiff_consumer:probe",
    ]
    run = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
    if failure is None and run.returncode == 0:
        return
    if failure and run.returncode and failure in run.stderr:
        print("Rejected negative control", failure)
        return
    raise SystemExit(run.stderr or "Expected an invalid consumer to be rejected")


def compile_rust(work, source, offline):
    project = work / "oracle"
    (project / "src").mkdir(parents=True)
    (project / "src/main.rs").write_text(source)
    (project / "Cargo.toml").write_text(f"""
[package]
name = "jiff_surface"
edition = "2024"
version = "0.0.0"

[dependencies]
jiff = {{version = "={VERSION}", features = ["static", "tzdb-bundle-always", "serde", "defmt"]}}
serde_core = "1"
defmt = "1"
""")
    command = ["cargo", "check", "--quiet"]
    if offline:
        command.append("--offline")
    subprocess.run(command, cwd=project, check=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("rustdoc", type=Path, help="all-feature JSON from a trusted Jiff checkout")
    cli.add_argument("--offline", action="store_true", help="use only cached Cargo dependencies")
    cli.add_argument(
        "--negative-controls", action="store_true", help="also reject two invalid consumers"
    )
    args = cli.parse_args()
    doc = json.loads(args.rustdoc.read_bytes())
    if doc["crate_version"] != VERSION or doc["index"][str(doc["root"])]["name"] != "jiff":
        cli.error(f"Expected rustdoc JSON for Jiff {VERSION}")
    if not any(name == "jiff::fmt::DefmtWrite" for name, _, _, _ in public_items(doc)):
        cli.error("Generate rustdoc with --all-features to include optional APIs")
    rust, _ = consumer(doc, False)
    rattle, counts = consumer(doc, True)
    with TemporaryDirectory() as temp:
        work = Path(temp)
        compile_rust(work, rust, args.offline)
        if args.negative_controls:
            missing = rattle.replace(
                "jiff::Timestamp::constant(", "jiff::Timestamp::missing_probe_method("
            )
            compile_rattle(work, missing, "missing_probe_method")
            wrong = rattle.replace("Neg<Output = jiff::SignedDuration>", "Neg<Output = bool>")
            compile_rattle(work, wrong, "Neg<Output = bool>")
        compile_rattle(work, rattle)
    for kind, count in sorted(counts.items()):
        print(kind, count)


if __name__ == "__main__":
    main()
