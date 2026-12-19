"""Exercise source archives from independent Bazel workspaces without downloads."""

import argparse
from contextlib import redirect_stderr, redirect_stdout
import io
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import xml.etree.ElementTree as ET

from catalog import (
    CODEGEN,
    NOTICES,
    ROOT,
    closure,
    inventory,
    public_libraries,
    source_bytes,
    values,
)
from guides import code_blocks, examples
from pack import LOCAL_LIBS, archive, binary, bundle, declaration, install, main as pack_cli

HERE = Path(__file__).resolve().parent


def pack(output, *args):
    # Exercise the public CLI and its emitted MODULE.bazel fragment. Running
    # in this process lets every archive use the same queried graph.
    stream = io.StringIO()
    with redirect_stdout(stream):
        pack_cli(["-o", str(output), *args])
    return stream.getvalue()


def check_selection(tmp):
    labels = ["//lib/regex:rattle_regex", "//lib/jsonschema:rattle_jsonschema"]
    first, second = tmp / "first.tar.gz", tmp / "second.tar.gz"
    pack(first, *labels)
    pack(second, *reversed(labels), labels[0])
    assert first.read_bytes() == second.read_bytes()
    with tarfile.open(first) as archive:
        root = "rattle-libs/rattle_libs/lib/"
        files = {p.removeprefix(root) for p in archive.getnames() if p.startswith(root)}
        assert {p.removesuffix("/BUILD.bazel") for p in files if p.endswith("/BUILD.bazel")} == {
            "json",
            "jsonschema",
            "native",
            "pcre2",
            "regex",
            "regex/progress",
            "serde",
            "serde/selection",
        }
        assert {
            "pcre2/src/ffi/meter.rt",
            "pcre2/LICENSE-MIT",
            "regex/unicode/LICENSE-UNICODE",
            "regex/progress/specs/Lib.antt",
        } <= files
        build = archive.extractfile("rattle-libs/example/BUILD.bazel").read().decode()
        assert "cc_deps = []" in build and "rattle_serde" not in build
        assert "rattle_pcre2" not in build
        guide = archive.extractfile("rattle-libs/README.md").read().decode()
        assert guide.count("PCRE2") == 1 and "PCRE2 8-bit 10.34+" in guide
        assert "OpenSSL" not in guide and "-l:" not in guide
        config = archive.extractfile("rattle-libs/example/.bazelrc").read().decode()
        assert "--remote_executor" not in config and "user.bazelrc" not in config

    invalid = [
        "//lib/json:rattle_json_test",
        "//lib/native:pcre2_8",
        "//lib/cryptography:rattle_crypto_aead_test_io_harness.crate",
        "//lib/uuid/codec:rattle_uuid_codec",
        "//lib/grpc/services:rattle_grpc_standard",
        "//lib/protobuf/codegen/examples:weather_pb",
        "//tools/tokei:tokei",
    ]
    error = io.StringIO()
    with redirect_stderr(error):
        try:
            pack(tmp / "invalid.tar.gz", *invalid)
        except SystemExit as exc:
            assert exc.code == 2
        else:
            raise AssertionError("accepted a non-public target")
    assert "unknown public library" in error.getvalue()
    assert all(label in error.getvalue() for label in invalid)


def check_guide(guide, selected):
    """Only public roots are importable. Native requirements are transitive."""
    advertised = set(re.findall(r"^- \[?`@rattle_libs(//lib/[^`]+)`", guide, re.M))
    public = public_libraries(selected)
    assert advertised == public, (advertised - public, public - advertised)
    expected = {
        option[3:]
        for label, rule in selected.items()
        if rule.get("class") == "cc_library" and not label.startswith("//lib/native:")
        for option in values(rule, "linkopts")
        if option.startswith("-l:")
    }
    actual = set(re.findall(r"`(lib[^\s`]+\.so(?:\.\d+)*)`", guide))
    assert actual == expected, (actual - expected, expected - actual)


def check_module(module, selected):
    for build in [*module.rglob("BUILD.bazel"), *module.rglob("*.bzl")]:
        text = build.read_text()
        for dependency in (
            "//tools",
            "rattle_test(",
            "py_test(",
            "@rules_shell",
            "@fixture_",
            "//examples/",
        ):
            assert dependency not in text, build
        if "rattle_binary(" in text:
            assert build.relative_to(module) == Path("lib/protobuf/codegen/BUILD.bazel")
    packages = {Path(label[2:].split(":")[0]) for label in selected}
    for path in (ROOT / "lib").rglob("*"):
        if not path.name.startswith(NOTICES) or not path.is_file():
            continue
        owner = next(
            (p for p in path.relative_to(ROOT).parents if (ROOT / p / "BUILD.bazel").exists()), None
        )
        if owner in packages:
            assert (module / path.relative_to(ROOT)).read_bytes() == path.read_bytes(), path
    # Generated tables, fonts, descriptor sets, proof inputs and the sources
    # that consume them must travel together, including private packages.
    for label, rule in selected.items():
        if rule.tag == "source-file":
            package, name = label[2:].split(":", 1)
            path = Path(package) / name
            assert (module / path).read_bytes() == source_bytes(path), path
    for assembly in (module / "lib/cryptography/vendor").glob("*"):
        if assembly.suffix in (".s", ".asm"):
            assert assembly.read_bytes() == (ROOT / assembly.relative_to(module)).read_bytes()
            assert (
                assembly.with_suffix(".json").exists() or assembly.with_suffix(".sha256").exists()
            )


def startup(example):
    return [
        "bazelisk",
        "--nosystem_rc",
        "--nohome_rc",
        "--host_jvm_args=-XX:ActiveProcessorCount=2",
        f"--output_base={example.parent / 'bazel'}",
    ]


def builder(tmp, executor):
    options = ["--local_resources=cpu=2", "--repository_disable_download", f"--distdir={tmp}"]
    if executor:
        options += [
            "--config=rbe",
            f"--remote_executor={executor}",
            "--jobs=32",
            "--remote_download_outputs=minimal",
        ]
    else:
        options.append("--jobs=2")

    def bazel(example, command, *targets, reuse=False):
        startup_args = startup(example)
        if not reuse:
            startup_args.append("--batch")
        if command == "test":
            targets = ("--nocache_test_results", *targets)
        result = subprocess.run([*startup_args, command, *options, *targets], cwd=example)
        if result.returncode:
            raise SystemExit(f"Bazel {command} failed with exit code {result.returncode}.")

    return bazel


def consumer(tmp, name, *labels, direct=False):
    root = tmp / name
    path = tmp / f"{name}.tar.gz"
    override = pack(path, *labels)
    with tarfile.open(path) as archive:
        members = [m for m in archive if not direct or m.name.startswith("rattle-libs/example/")]
        archive.extractall(root, members=members, filter="data")
    example = root / "rattle-libs/example"
    if direct:
        # Use the exact MODULE.bazel snippet printed by pack.py. --distdir
        # lets Bazel read this local archive with repository downloads off.
        module = example / "MODULE.bazel"
        module.write_text(module.read_text().replace(LOCAL_LIBS, override))
        assert not (example.parent / "rattle_libs").exists()
    # Share only the pinned upstream toolchain and Bazel's repository cache.
    toolchain = (ROOT / ".rattle").resolve()
    if not os.access(toolchain / "rattle/build/rattle", os.X_OK):
        raise SystemExit("Build Rattle with tools/bootstrap.sh before running this test.")
    subprocess.run(
        ["tools/bootstrap.sh"],
        check=True,
        cwd=example,
        env={**os.environ, "RATTLE_HOME": str(toolchain)},
    )
    return example


def sample(path, index=0):
    return list(code_blocks(path.read_text()))[index]


def test_runner(example):
    """Keep harness dependencies out of the archive and off the application path."""
    with (example / "MODULE.bazel").open("a") as module:
        module.write(declaration('bazel_dep(name = "rules_shell"') + "\n")
    runner = example / "run.sh"
    runner.write_text('#!/bin/sh\nexec "$@"\n')
    runner.chmod(0o755)
    build = example / "BUILD.bazel"
    build.write_text('load("@rules_shell//shell:sh_test.bzl", "sh_test")\n' + build.read_text())


def add_test(example, name, inputs, *, support=()):
    """Declare every executable and fixture so remote tests need no checkout."""
    args = ["python3"] if inputs[0].endswith(".py") else []
    args.extend(f"./$(rootpath {label})" for label in inputs)
    with (example / "BUILD.bazel").open("a") as build:
        build.write(f"""
sh_test(
    name = "{name}",
    size = "small",
    srcs = ["run.sh"],
    args = {args!r},
    data = {[*inputs, *support]!r},
)
""")


def check_program(bazel, example):
    test_runner(example)
    add_test(example, "consumer_test", [":app"])
    bazel(example, "test", "//:consumer_test")


def check_checkout(bazel, tmp, template):
    """The full source tree must also work as a dependency, without packing."""
    # Keep the example's local_path_override. Only the sibling module changes.
    example = tmp / "checkout/example"
    shutil.copytree(template, example, symlinks=True)
    (example.parent / "rattle_libs").symlink_to(ROOT, target_is_directory=True)
    test_runner(example)
    add_test(example, "consumer_test", [":app"])
    # The checkout also exposes the two CLIs. Run their existing black-box
    # tests from this workspace so private or missing labels fail here.
    for package, target in (("ripgrep", "rg"), ("tokei", "tokei")):
        script = f"{package}.py"
        shutil.copyfile(ROOT / "tools" / package / "tests/commands.py", example / script)
        add_test(example, f"{package}_test", [script, f"@rattle_libs//tools/{package}:{target}"])
    bazel(example, "test", "//:all")


def check_text(bazel, tmp):
    example = consumer(tmp, "text", "//lib/rune/text:rune_text")
    root = example.parent / "rattle_libs/lib/rune"
    assert (root / "text/geometry/BUILD.bazel").is_file()
    assert (root / "LICENSE").is_file() and not (root / "host").exists()
    guide = (example.parent / "README.md").read_text()
    assert "libpango-1.0.so.0" in guide and "libSDL" not in guide
    (example / "src/main.rt").write_text(sample(HERE / "README.md", 1))
    check_program(bazel, example)


def check_rune(bazel, tmp):
    example = consumer(
        tmp,
        "rune",
        "//lib/rune/image:rune_image",
        "//lib/rune/kit:rune_kit",
        "//lib/rune/runtime:rune_runtime",
        "//lib/rune/text:rune_text",
    )
    lib = example.parent / "rattle_libs/lib"
    assert not (lib / "rune/host").exists()
    assert not (lib / "rune/gpu").exists()
    assert not list((lib / "rune/font/fixtures").glob("*.b64"))
    assert (lib / "highlights/vendor/highlights.wasm").is_file()
    assert (lib / "highlights/vendor/LICENSE-APACHE").is_file()
    shutil.copyfile(HERE / "rune.rt", example / "src/main.rt")
    check_program(bazel, example)


def check_digest(bazel, tmp):
    example = consumer(tmp, "digest", "//lib/digest:rattle_digest")
    (example / "src/main.rt").write_text(sample(ROOT / "lib/digest/README.md"))
    module = example.parent / "rattle_libs"
    assert not list(module.rglob("*.asm"))
    assert "rules_python" not in (module / "MODULE.bazel").read_text()
    vendor = Path("lib/cryptography/vendor")
    for script in ("verify.py", "elf.py"):
        shutil.copyfile(ROOT / vendor / script, example / script)
    shutil.copyfile(module / vendor / "sha256.sha256", example / "sha256.sha256")
    test_runner(example)
    add_test(
        example,
        "digest_test",
        ["verify.py", ":app", ":app.imports", "sha256.sha256"],
        support=["elf.py"],
    )
    bazel(example, "test", "//:digest_test")


def pinned_protoc():
    """Resolve the exact tool from the checkout's verified repository cache."""
    xml = subprocess.check_output(
        [
            "bazelisk",
            "query",
            "--repository_disable_download",
            "--noshow_progress",
            "--output=xml",
            "@fixture_protoc//:bin/protoc",
        ],
        cwd=ROOT,
    )
    location = ET.fromstring(xml).find("source-file").attrib["location"]
    return Path(location.rsplit(":", 2)[0])


def weather_bindings(app, attrs, grpc):
    """Resolve the generated weather_pb import used by the codegen guide."""
    return (
        'load("@rattle_libs//lib/protobuf/codegen:defs.bzl", "rattle_proto_library")\n'
        + f'rattle_proto_library(name = "weather_pb", {attrs}, grpc = {grpc})\n'
        + app.replace("    deps = [", '    deps = [\n        ":weather_pb",')
    )


def check_bindings(bazel, example, *, grpc=False, protoc=False):
    # Only the consumer supplies the application schema and program.
    inputs = ROOT / "lib/protobuf/codegen"
    if grpc:
        (example / "src/main.rt").write_text(sample(inputs / "README.md"))
    else:
        assert not (example.parent / "rattle_libs/lib/grpc").exists()
        shutil.copyfile(HERE / "messages.rt", example / "src/main.rt")
    test_runner(example)
    add_test(example, "bindings_test", [":app"])
    build = example / "BUILD.bazel"
    app = build.read_text()
    assert "cc_deps" not in app
    assert "rules_cc" not in (example.parent / "rattle_libs/MODULE.bazel").read_text()
    sources = {'descriptor = "weather.pb"': ["weather.pb"]}
    if protoc:
        shutil.copy(pinned_protoc(), example / "protoc")
        flags = 'srcs = ["weather.proto"], imports = ["station.proto"], protoc = ":protoc"'
        sources[flags] = ["weather.proto", "station.proto"]
    for attrs, files in sources.items():
        for name in files:
            shutil.copyfile(inputs / "examples" / name, example / name)
        build.write_text(weather_bindings(app, attrs, grpc))
        bazel(example, "test", "//:bindings_test")


def check_individual(bazel, tmp, template, targets, direct):
    # Reuse the compiler cache. Each root still gets a separate, integrity-
    # pinned source archive, with no other packages on the search path.
    example = tmp / "individual/rattle-libs/example"
    shutil.copytree(template, example, symlinks=True)
    labels = public_libraries(targets)
    programs = {}
    for label in sorted(labels):
        selected = closure({label}, targets)
        files = bundle({label}, selected)
        check_guide(files["README.md"].decode(), selected)
        path = tmp / (label.split(":")[1] + ".tar.gz")
        archive(path, files)
        module = files["example/MODULE.bazel"].decode().replace(LOCAL_LIBS, install(path))
        if label in direct:
            program = direct[label]
            source = program.source
            build = binary(program.imports, selected, const_eval="const " in source)
        else:
            # A guide may also use a separate library. Check that the minimal
            # archive links by itself, then compile the guide with both.
            source = files["example/src/main.rt"].decode()
            build = files["example/BUILD.bazel"].decode()
        programs[label] = (module, build, source)

    try:
        for label, (module, build, program) in programs.items():
            (example / "MODULE.bazel").write_text(module)
            (example / "BUILD.bazel").write_text(build)
            (example / "src/main.rt").write_text(program)
            print(f"Building {label}", flush=True)
            bazel(
                example,
                "build",
                "--noshow_progress",
                "--ui_event_filters=-info",
                "//:app",
                reuse=True,
            )
    finally:
        subprocess.run([*startup(example), "shutdown"], check=True, cwd=example)
    print(
        f"Built {len(labels)} separate consumers, including {len(direct)} README examples.",
        flush=True,
    )


def check_guides(bazel, example, targets, programs):
    """Compile a batch of guide examples using the complete archive."""
    public = public_libraries(targets)
    checks = []
    for key, program in programs.items():
        selected = closure(program.imports, targets)
        if program.imports <= public:
            name = key.removeprefix("//").removesuffix(".md").replace(":", "/")
            folder = example / "guides" / name
            folder.mkdir(parents=True)
            checks.append(f"//guides/{name}:guide")
        else:
            # The only legal consumer may be the owning package itself. Add
            # the program to the disposable extraction without changing
            # visibility or the archive distributed to users.
            package = key[2:].split(":")[0]
            folder = example.parent / "rattle_libs" / package
            checks.append(f"@rattle_libs//{package}:guide")
        build = folder / "BUILD.bazel"
        rule = binary(
            program.imports,
            selected,
            name="guide",
            source="guide.rt",
            const_eval="const " in program.source,
        )
        (folder / "guide.rt").write_text(program.source)
        if "weather_pb::" in program.source:
            fixture = ROOT / "lib/protobuf/codegen/examples/weather.pb"
            shutil.copyfile(fixture, folder / fixture.name)
            rule = weather_bindings(rule, 'descriptor = "weather.pb"', grpc=True)
        header, body = rule.split("\n\n", 1)
        original = build.read_text() if build.exists() else ""
        build.write_text(f"{header}\n{original}\n{body}")
    if checks:
        bazel(example, "build", "--keep_going", *checks)
        print(f"Built {len(checks)} guide examples from the complete archive.", flush=True)


def check_tools(bazel, example, targets, proofs):
    programs = ["@rattle_libs//lib/protobuf/codegen:protoc-gen-rattle"]
    if proofs:
        for label, rule in sorted(closure(public_libraries(targets), targets).items()):
            if (
                rule.get("class") == "_library"
                and rule.find("boolean[@name='proved'][@value='false']") is None
            ):
                programs.append("@rattle_libs" + label)
    bazel(example, "build", *programs)
    if proofs:
        print(f"Built {len(programs) - 1} exported libraries with proof checks.", flush=True)


def check_loopback(bazel, tmp):
    """Rebuild the transport peers outside the checkout and run on localhost."""
    example = consumer(
        tmp,
        "loopback",
        "//lib/tls:rattle_tls",
        "//lib/http:rattle_http",
        "//lib/http2:rattle_http2",
        "//lib/http2/tls:rattle_http2_tls",
        "//lib/websocket:rattle_websocket",
        "//lib/websocket/http2:rattle_websocket_http2",
    )
    peers = {
        "tls": "tls/tests/probe.rt",
        "mqtt": "tls/examples/mqtt.rt",
        "client": "http/tests/upload.rt",
        "h2": "http2/tls/tests/endpoint.rt",
        "ws": "websocket/tests/probe.rt",
    }
    build = example / "BUILD.bazel"
    app = build.read_text()
    sources = {name: (ROOT / "lib" / src).read_text() for name, src in peers.items()}
    for name, package in (
        ("secure", "tls"),
        ("secure_h2", "http2/tls"),
        ("echo", "websocket"),
        ("tunnel", "websocket/http2"),
    ):
        sources[name] = sample(example.parent / "rattle_libs/lib" / package / "README.md")
    for name, source in sources.items():
        (example / name / "src").mkdir(parents=True)
        (example / name / "BUILD.bazel").write_text(
            'package(default_visibility = ["//:__pkg__"])\n' + app
        )
        (example / name / "src/main.rt").write_text(source)
    build.write_text("")
    test_runner(example)
    for test, args in [
        ("tls/tests/tls.py", ["tls", "mqtt"]),
        ("http/tests/https.py", ["client"]),
        ("http2/tls/tests/loopback.py", ["h2"]),
        ("websocket/tests/interop.py", ["ws"]),
    ]:
        script = Path(test).name
        shutil.copyfile(ROOT / "lib" / test, example / script)
        add_test(example, args[0] + "_test", [script, *(f"//{name}:app" for name in args)])
    shutil.copyfile(HERE / "secure_guides.py", example / "secure_guides.py")
    add_test(
        example,
        "tls_guides_test",
        ["secure_guides.py", "//secure:app", "//secure_h2:app"],
        support=["loopback.py"],
    )
    for name in ("echo", "tunnel"):
        add_test(example, name + "_guide_test", [f"//{name}:app"])
    bazel(example, "test", "//:all")


def check_consumers(bazel, tmp, args):
    check_selection(tmp)
    jobs = consumer(
        tmp, "jobs", "//lib/json:rattle_json", "//lib/sqlite:rattle_sqlite", direct=True
    )
    (jobs / "src/main.rt").write_text(sample(HERE / "README.md"))
    check_program(bazel, jobs)
    check_text(bazel, tmp)
    check_rune(bazel, tmp)
    check_digest(bazel, tmp)

    messages = consumer(tmp, "messages", CODEGEN, "//lib/protobuf:rattle_protobuf")
    check_bindings(bazel, messages)
    grpc = consumer(tmp, "grpc", "//lib/grpc/services:rattle_grpc_services")
    check_bindings(bazel, grpc, grpc=True, protoc=args.protoc)
    if args.loopback:
        check_loopback(bazel, tmp)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--remote-executor",
        metavar="URL",
        help="send isolated builds to a trusted Bazel executor instead of building locally",
    )
    parser.add_argument(
        "--protoc", action="store_true", help="also compile imported .proto sources"
    )
    parser.add_argument("--proofs", action="store_true", help="build the exported proved libraries")
    parser.add_argument(
        "--loopback", action="store_true", help="exercise local TLS, HTTP and WebSocket peers"
    )
    parser.add_argument(
        "--guides-only",
        action="store_true",
        help="compile guide examples from one complete archive",
    )
    args = parser.parse_args()
    if args.remote_executor is not None and not args.remote_executor.strip():
        parser.error("Supply a trusted --remote-executor URL or omit the option to build locally.")
    if args.guides_only and (args.loopback or args.proofs or args.protoc):
        parser.error("--guides-only cannot be combined with --loopback, --proofs or --protoc")
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        bazel = builder(tmp, args.remote_executor)
        full = consumer(tmp, "all", "--all")
        targets = inventory()
        selected = closure(public_libraries(targets), targets)
        module = full.parent / "rattle_libs"
        check_module(module, selected)
        requirements = (full.parent / "README.md").read_text()
        check_guide(requirements, selected)
        for name in ("libcrypto", "libssl", "libgcrypt", "PCRE2", "libpq", "SQLite"):
            assert requirements.count(name) == 1, name
        assert "PCRE2 8-bit 10.34+" in requirements and "-l:" not in requirements
        direct, additional, issues = examples(module, targets)
        if issues:
            print("Guide coverage issues:", *issues, sep="\n", file=sys.stderr)
        if args.guides_only:
            check_guides(bazel, full, targets, direct | additional)
        else:
            check_consumers(bazel, tmp, args)
            check_individual(bazel, tmp, full, targets, direct)
            (full / "src/main.rt").write_bytes((HERE / "smoke.rt").read_bytes())
            check_checkout(bazel, tmp, full)
            check_program(bazel, full)
            check_tools(bazel, full, targets, args.proofs)
            check_guides(bazel, full, targets, additional)
        if issues:
            raise SystemExit(f"Found {len(issues)} guide coverage issues.")


if __name__ == "__main__":
    main()
