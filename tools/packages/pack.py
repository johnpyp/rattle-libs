"""Export public Rattle libraries and a separate, ready-to-build consumer."""

import argparse
import ast
import base64
from functools import cache
import gzip
import hashlib
import io
from pathlib import Path
import re
import subprocess
import tarfile

from catalog import (
    PLUGIN,
    ROOT,
    closure,
    inventory,
    package_files,
    public_libraries,
    source_bytes,
    values,
)

LOCAL_LIBS = """bazel_dep(name = "rattle_libs")
local_path_override(module_name = "rattle_libs", path = "../rattle_libs")"""

# A consumer has its own executor, tool paths and targets. Never copy the
# exporter's private settings or repository-specific download filters.
EXAMPLE_RC = b"""build --@rules_rust//rust/toolchain/channel=nightly
build --incompatible_strict_action_env
build --sandbox_default_allow_network=false
test --test_output=errors

build:rbe --spawn_strategy=remote --noremote_local_fallback
build:rbe --remote_retries=1 --remote_timeout=360s
build:rbe --copt=-MMD
build:rbe --define=rattle_link=soname
"""


@cache
def declarations():
    source = (ROOT / "MODULE.bazel").read_text()
    return [ast.get_source_segment(source, node) for node in ast.parse(source).body]


def declaration(prefix):
    matches = [code for code in declarations() if code.startswith(prefix)]
    if len(matches) != 1:
        raise ValueError(f"expected a single {prefix} declaration in MODULE.bazel")
    return matches[0]


def modules(selected):
    """The root consumer controls overrides and the rules_rust toolchain."""
    rattle = declaration('bazel_dep(name = "rattle"')
    module = [
        'module(name = "rattle_libs")',
        rattle,
    ]
    kinds = {rule.get("class") for rule in selected.values()}
    if "cc_library" in kinds:
        module.append(declaration('bazel_dep(name = "rules_cc"'))
    if "py_binary" in kinds:
        module.append(declaration('bazel_dep(name = "rules_python"'))
    example = [
        'module(name = "example")',
        LOCAL_LIBS,
        rattle,
        'local_path_override(module_name = "rattle", path = ".rattle/rattle")',
        declaration('bazel_dep(name = "rules_rust"'),
        declaration("rust = use_extension("),
        declaration("rust.toolchain("),
        declaration("use_repo(rust,"),
        declaration('register_toolchains("@rust_toolchains'),
    ]
    return "\n".join(module) + "\n", "\n".join(example) + "\n"


def native_requirements(selected):
    # A select() can emit both a development flag and a versioned soname
    # in a query. The native target identifies the one required library.
    libraries = {
        label.split(":")[1]
        for label, rule in selected.items()
        if label.startswith("//lib/native:") and rule.get("class") == "cc_library"
    }
    if "ssl" in libraries:
        libraries.discard("crypto")
    requirements = {
        "crypto": "OpenSSL 3+ libcrypto",
        "pcre2_8": "Unicode-enabled PCRE2 8-bit 10.34+",
        "gcrypt": "libgcrypt 1.10+",
        "pq": "Thread-safe libpq",
        "sqlite3": "Thread-safe SQLite 3.37+",
        "ssl": "OpenSSL 3 or 4 libssl and libcrypto, plus a CA bundle",
    }
    if unknown := libraries - requirements.keys():
        raise ValueError(f"missing installation instructions for {sorted(unknown)}")
    return [requirements[name] for name in sorted(libraries)]


def shared_libraries(selected):
    """Find Linux bindings that link exact sonames even on a developer machine."""
    for label, rule in sorted(selected.items()):
        if rule.get("class") != "cc_library" or label.startswith("//lib/native:"):
            continue
        links = values(rule, "linkopts")
        sonames = [option[3:] for option in links if option.startswith("-l:")]
        if sonames:
            yield label, sonames


def guide(requested, selected, files, revision):
    """Report the native dependencies of this selection, including transitive ones."""
    text = Path(__file__).with_name("consumer.md").read_text()
    upstream = f"https://github.com/anthropics/rattle/tree/{revision}"
    lines = [text, f"[Pinned Rattle revision `{revision}`]({upstream})"]
    if hosted(selected):
        lines += ["", "This selection uses glibc 2.34+. Keep `cc_deps = []` on the binary."]
    if "//lib/cryptography:rattle_crypto_core" in selected:
        lines += [
            "",
            "The bundled [assembly](rattle_libs/lib/cryptography/vendor/README.md) requires x86-64-v3 and CPUID.",
        ]
    if libraries := native_requirements(selected):
        lines += ["", "Install the development files for these libraries.", ""]
        lines += [f"- {library}" for library in libraries]
        lines += [
            "",
            "For remote builds, install the [versioned runtime libraries](rattle_libs/lib/native/BUILD.bazel)",
            "on the executor.",
        ]
    if bindings := list(shared_libraries(selected)):
        lines += [
            "",
            "## Linux shared libraries",
            "",
            "Install these exact shared libraries on the build machine or remote",
            "executor and on the host that runs your program.",
            "",
        ]
        for label, sonames in bindings:
            package = label[2:].split(":")[0]
            names = ", ".join(f"`{name}`" for name in sonames)
            lines.append(f"- [`{package}`](rattle_libs/{package}/BUILD.bazel) requires {names}.")

    if PLUGIN in selected:
        lines += [
            "",
            "## Generate Protobuf bindings",
            "",
            '`load("@rattle_libs//lib/protobuf/codegen:defs.bzl", "rattle_proto_library")`',
            "",
            "Use `descriptor` for a self-contained descriptor set. With `srcs`,",
            "pass a `protoc` executable label for remote builds. Local builds",
            "can use `/usr/bin/protoc`. See the",
            "[generator guide](rattle_libs/lib/protobuf/codegen/README.md).",
        ]
        if "//lib/grpc/services:rattle_grpc_services" not in selected:
            lines += ["For `grpc = True`, also export `//lib/grpc/services:rattle_grpc_services`."]

    for title, labels in (
        ("Selected libraries", requested),
        ("Also available", public_libraries(selected) - requested),
    ):
        if not labels:
            continue
        lines += ["", f"## {title}", ""]
        for label in sorted(labels):
            readme = "rattle_libs/" + label[2:].split(":")[0] + "/README.md"
            entry = f"`@rattle_libs{label}`"
            lines.append(f"- [{entry}]({readme})" if readme in files else f"- {entry}")
    return "\n".join(lines) + "\n"


def hosted(selected):
    return any(rule.find("label[@name='shims']") is not None for rule in selected.values())


def binary(requested, selected, *, name="app", source=None, const_eval=False):
    deps = "".join(f'        "@rattle_libs{label}",\n' for label in sorted(requested))
    options = ""
    if source:
        options += f'    root = "{source}",\n    srcs = ["{source}"],\n'
    if hosted(selected):
        options += "    cc_deps = [],\n"
    if const_eval:
        options += "    const_eval = True,\n"
    return f"""load("@rattle//bazel:rules.bzl", "rattle_binary")

rattle_binary(
    name = "{name}",
{options}    proved = False,
    deps = [
{deps}        "@rattle//library/std",
    ],
)
"""


@cache
def toolchain():
    script = (ROOT / "tools/bootstrap.sh").read_text()
    pin = re.search(r"^revision=([a-f0-9]{40})$", script, re.M)
    if not pin:
        raise ValueError("expected a full Rattle revision in tools/bootstrap.sh")
    revision = pin[1]
    head = subprocess.check_output(["git", "-C", ROOT / ".rattle", "rev-parse", "HEAD"], text=True)
    if head.strip() != revision:
        raise ValueError(f"expected upstream Rattle revision {revision}")
    return revision, script


def bundle(requested, selected):
    revision, script = toolchain()
    module, example = modules(selected)
    files = {
        "rattle_libs/MODULE.bazel": module.encode(),
        "example/MODULE.bazel": example.encode(),
        "example/.tool-versions": (ROOT / ".tool-versions").read_bytes(),
        "example/.bazelversion": (ROOT / ".bazelversion").read_bytes(),
        "example/.bazelrc": EXAMPLE_RC,
        "example/REPO.bazel": b'ignore_directories([".rattle", "bazel-*"])\n',
        "example/tools/bootstrap.sh": script.encode(),
        "example/src/main.rt": b'#![dialect(Rust)]\n\nfn main() {\n    println!("Rattle libraries linked.");\n}\n',
    }
    for path, content in package_files(selected):
        files[f"rattle_libs/{path}"] = (
            content.encode() if content is not None else source_bytes(path)
        )

    files["example/BUILD.bazel"] = binary(requested, selected).encode()
    files["README.md"] = guide(requested, selected, files, revision).encode()
    return files


def archive(path, files):
    # Stable order, timestamps, owners and permissions, including the gzip header.
    with path.open("wb") as output, gzip.GzipFile(
        filename="", mode="wb", fileobj=output, mtime=0
    ) as gz:
        with tarfile.open(mode="w", fileobj=gz) as tar:
            for name, content in sorted(files.items()):
                info = tarfile.TarInfo(f"rattle-libs/{name}")
                info.size = len(content)
                info.mode = 0o755 if name == "example/tools/bootstrap.sh" else 0o644
                tar.addfile(info, io.BytesIO(content))


def install(path):
    """The archive is usable directly from MODULE.bazel without extraction."""
    digest = base64.b64encode(hashlib.sha256(path.read_bytes()).digest()).decode()
    return f"""bazel_dep(name = "rattle_libs")
archive_override(
    module_name = "rattle_libs",
    urls = ["{path.resolve().as_uri()}"],
    strip_prefix = "rattle-libs/rattle_libs",
    integrity = "sha256-{digest}",
)"""


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list", action="store_true", help="list public library labels")
    parser.add_argument("--all", action="store_true", help="include every public library")
    parser.add_argument("-o", "--output", type=Path, help="destination .tar.gz")
    parser.add_argument(
        "labels", nargs="*", help="one or more public //lib/...:name labels from --list"
    )
    args = parser.parse_args(argv)
    if args.list:
        if args.all or args.labels or args.output:
            parser.error("--list takes no other arguments")
    elif not args.output or args.all == bool(args.labels):
        parser.error("supply -o and either --all or library labels")
    try:
        targets = inventory()
        public = public_libraries(targets)
        if args.list:
            print(*sorted(public), sep="\n")
            return
        requested = public if args.all else set(args.labels)
        if missing := requested - public:
            parser.error("unknown public library, see --list: " + ", ".join(sorted(missing)))
        selected = closure(requested, targets)
        files = bundle(requested, selected)
        archive(args.output, files)
        print(install(args.output))
    except subprocess.CalledProcessError as error:
        parser.error(f"{error.cmd[0]} failed with exit code {error.returncode}")
    except (ValueError, OSError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
