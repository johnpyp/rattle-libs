"""Read Bazel's library graph and keep the declarations that produce it."""

import ast
from functools import cache
import os
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
CODEGEN = "//lib/protobuf/codegen:rattle_protobuf_codegen"
PLUGIN = "//lib/protobuf/codegen:protoc_gen_rattle"
PROTO_RULE = Path("lib/protobuf/codegen/defs.bzl")
QUERY = f"""
let rules = kind("^(_library|_source|_shims|rust_library_group|rust_library|cc_library|config_setting|genrule|py_binary) rule", //lib/...) in
  ($rules except attr(generator_function, "^(rattle_binary|rattle_test)$", $rules)
          except attr(keeps_tests, "1", $rules)
          except attr(testonly, "1", $rules))
  + {PLUGIN} + kind("source file", //lib/...:*)
"""
NOTICES = ("LICENSE", "NOTICE", "COPYRIGHT", "COPYING")


def values(rule, attr):
    return [e.attrib["value"] for e in rule.findall(f"list[@name='{attr}']/*")]


@cache
def inventory():
    """Share one Bazel graph across all selections in this export or verification."""
    xml = subprocess.check_output(
        [
            "bazelisk",
            "query",
            "--noshow_progress",
            "--noimplicit_deps",
            "--output=xml",
            "--noxml:default_values",
            QUERY,
        ],
        cwd=ROOT,
    )
    targets = {}
    for rule in ET.fromstring(xml):
        targets[rule.attrib["name"]] = rule
        for output in rule.findall("rule-output"):
            targets[output.attrib["name"]] = rule
    return targets


def libraries(targets):
    """Yield source and generated libraries, excluding executable wrappers."""
    # A hosted binary or test under a wrapper macro also emits a public
    # NAME.crate library. Only the executable should refer to that target.
    for label, rule in targets.items():
        if rule.get("class") == "_library" and not label.endswith(".crate"):
            yield label, rule


def public_libraries(targets):
    return {
        label
        for label, rule in libraries(targets)
        if "//visibility:public" in values(rule, "visibility")
        and rule.find("string[@name='generator_function'][@value='rattle_proto_library']") is None
    }


def closure(requested, targets):
    """Follow explicit inputs, including FFI shims, build tools and their files."""
    selected = {}
    todo = [(label, "selection") for label in requested]
    if CODEGEN in requested:
        # Also expose the standalone protoc-gen-rattle command.
        todo.append(("//lib/protobuf/codegen:plugin", CODEGEN))
    while todo:
        name, parent = todo.pop()
        if name.startswith("@rattle//library/"):
            continue
        if name not in targets or not name.startswith("//lib/"):
            raise ValueError(f"{parent} needs unsupported dependency {name}")
        rule = targets[name]
        label = rule.attrib["name"]
        if label in selected:
            continue
        selected[label] = rule
        if rule.get("class") == "_source":
            # The plugin is an implicit exec dependency of rattle_proto_library.
            todo.append((PLUGIN, label))
        tests = rule.find("label[@name='with_tests']")
        for edge in rule.findall("rule-input"):
            dep = edge.attrib["name"]
            if tests is None or dep != tests.attrib["value"]:
                todo.append((dep, label))
    return selected


@cache
def source_bytes(path):
    """Reuse the same file contents for overlapping archives in a verification run."""
    source = (ROOT / path).resolve()
    if not source.is_relative_to(ROOT / "lib"):
        raise ValueError(f"input escapes lib/: {path}")
    return source.read_bytes()


@cache
def documentation(package):
    paths = set()
    # Small sublibraries can share a license with a parent package.
    for parent in package.parents:
        if parent == Path("lib"):
            break
        for path in (ROOT / parent).iterdir():
            if path.is_file() and path.name.startswith(NOTICES):
                paths.add(path.relative_to(ROOT))
    for folder, dirs, files in os.walk(ROOT / package):
        path = Path(folder)
        dirs[:] = [d for d in dirs if not (path / d / "BUILD.bazel").exists()]
        for name in files:
            if name.endswith(".md") or name.startswith(NOTICES):
                paths.add((path / name).relative_to(ROOT))
    return frozenset(paths)


def build_file(path, lines):
    """Keep each selected macro call once and only the symbols it loads."""
    source = source_bytes(path).decode()
    symbols, loads, body = {}, {}, []
    for node in ast.parse(source, filename=str(path)).body:
        if not isinstance(node, ast.Expr) or not isinstance(node.value, ast.Call):
            continue
        call = node.value
        if isinstance(call.func, ast.Name) and call.func.id == "load":
            for symbol in call.args[1:]:
                symbols[symbol.value] = call.args[0].value
        if node.lineno not in lines:
            continue

        # rattle_library recreates a .tests target. Its test-only deps need
        # not exist in a source module used by downstream binaries.
        if any(kw.arg == "test_deps" for kw in call.keywords):
            call.keywords = [kw for kw in call.keywords if kw.arg != "test_deps"]
            args = [ast.get_source_segment(source, arg) for arg in call.args + call.keywords]
            body.append(f"{call.func.id}({', '.join(args)})")
        else:
            body.append(ast.get_source_segment(source, node))
        for ref in ast.walk(call):
            if not isinstance(ref, ast.Name) or ref.id in (
                "glob",
                "genrule",
                "select",
                "config_setting",
            ):
                continue
            if ref.id not in symbols:
                raise ValueError(f"unsupported BUILD reference {ref.id} at {path}:{node.lineno}")
            module = symbols[ref.id]
            loads.setdefault(module, set()).add(ref.id)
    if len(body) != len(lines):
        raise ValueError(f"expected standalone declarations in {path}")
    header = [
        f'load("{module}", ' + ", ".join(f'"{name}"' for name in sorted(names)) + ")"
        for module, names in sorted(loads.items())
    ]
    return "\n\n".join(["\n".join(header), *body]) + "\n", loads


def package_files(selected):
    packages, paths = {}, set()
    for label, rule in selected.items():
        package, name = label[2:].split(":", 1)
        package = Path(package)
        if rule.tag == "source-file":
            path = package / name
            paths.add(path)
            # Include the upstream verification manifest for each selected routine.
            if path.suffix in (".asm", ".s"):
                for suffix in (".json", ".sha256"):
                    if (ROOT / path.with_suffix(suffix)).is_file():
                        paths.add(path.with_suffix(suffix))
        else:
            line = int(rule.attrib["location"].rsplit(":", 2)[1])
            packages.setdefault(package, set()).add(line)

    if PLUGIN in selected:
        paths.add(PROTO_RULE)
    for package, lines in packages.items():
        build = package / "BUILD.bazel"
        content, loads = build_file(build, lines)
        yield build, content
        for module in loads:
            if module.startswith(":"):
                paths.add(package / module[1:])
            elif module.startswith("//lib/"):
                paths.add(Path(module[2:].replace(":", "/")))
            elif not module.startswith(("@rattle//", "@rules_cc//", "@rules_python//")):
                raise ValueError(f"unsupported load {module} in {build}")
        paths.update(documentation(package))
    for path in sorted(paths):
        yield path, None
