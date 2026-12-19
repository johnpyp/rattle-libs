"""Import only the transitive closure of the selected upstream assembly routines."""

import base64
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import tempfile

from catalog import GROUPS
from elf import Symbols
from expand import expand
from refresh import PACKAGE, CHECKSUM, REVISION

HERE = Path(__file__).resolve().parent
FUNCTION = re.compile(
    r'pub\(crate\) unsafe extern "sysv64" fn (\w+)\([^\n]*? \{\n'
    r'    core::arch::naked_asm!\(\n        r#"(.*?)\n\.p2align 6"#,(.*?)\n    \)\n}',
    re.DOTALL,
)


def release(path):
    if hashlib.sha256(Path(path).read_bytes()).hexdigest() != CHECKSUM:
        raise ValueError("unexpected assembly archive")
    with tarfile.open(path) as archive:
        files = {
            item.name[len(PACKAGE) + 1 :]: archive.extractfile(item).read().decode()
            for item in archive
            if item.isfile() and item.name.startswith(PACKAGE + "/")
        }
    if json.loads(files[".cargo_vcs_info.json"])["git"]["sha1"] != REVISION:
        raise ValueError("wrong release")
    return files


# The caller in core/cpu.rt adds these optional feature checks on top of
# Rattle's x86-64-v3 baseline. Reject unrelated extensions at import time.
BASELINE = {"SSSE3", "AVX", "AVX2", "BMI1", "BMI2"}


def check_features(name, source):
    feature_const = re.search(name.upper() + r"_FEATURES: (.*?);", source)
    if not feature_const:
        return
    features = set(re.findall(r"feature::([A-Z0-9_]+)", feature_const[1]))
    extra = features - BASELINE
    if name.lower().endswith("_shani") and "sha256" in name.lower():
        extra.discard("SHA")
    if name.startswith("vg_x25519_") and name.endswith("_adx"):
        extra.discard("ADX")
    if name.startswith("vg_aes_") and ("aesni" in name or "pclmul" in name):
        extra -= {"AES", "PCLMULQDQ"}
    if extra or not features:
        raise ValueError(f"unaudited instruction set requirements for {name}: {features}")


def functions(source):
    """Resolve only name-preserving sym operands from the published naked_asm!."""
    for name, body, declarations in FUNCTION.findall(source):
        names = set(re.findall(r"\{(\w+)\}", body))
        bindings = re.findall(r"(\w+) = sym [\w:]+::(\w+),", declarations)
        if any(arg != target for arg, target in bindings) or names != {arg for arg, _ in bindings}:
            raise ValueError(f"unrecognized symbol binding in {name}")
        yield name, body


def listing(checkout, path, name, template):
    """Read the separate, human-readable Lean listing for this release function."""
    directory = Path(checkout) / "crates/verified-garbage-asm-x86_64/assembly"
    source = directory / Path(path).relative_to("src").with_suffix(".s")
    body = source.read_text().split(f"\n{name}:\n", 1)[1].split("\t.p2align 6", 1)[0].rstrip()
    if re.findall(r"\{(\w+)\}", body) != re.findall(r"\{(\w+)\}", template):
        raise ValueError(f"symbol references differ in the listing for {name}")
    # Lean's diagnostic form prints symbolic LEAs without the ELF RIP operand.
    return re.sub(r"\blea (\w+), (\{\w+\})", r"lea \1, [rip + \2]", body)


def assemble(source, obj):
    subprocess.run(
        ["clang", "-c", "-x", "assembler", "-", "-o", obj],
        input=source,
        text=True,
        check=True,
    )


class Group:
    def __init__(self, group, files, entries):
        self.files = files
        self.prefix = "rattle_vg_" + group + "__"
        self.code = {}
        self.constants = {}
        self.tables = {}
        self.public = [f"vg_{name}" for name in entries if not name.startswith("VG_")]
        for path, source in files.items():
            if re.fullmatch(r"src/\w+\.rs", path):
                for name, body in functions(source):
                    if name in self.public:
                        check_features(name, source)
                        self.code[name] = (path, body)
        missing = set(self.public) - self.code.keys()
        if missing:
            raise ValueError(f"missing public symbols: {missing}")
        for name in entries:
            if name.startswith("VG_"):
                self.table(name)
        for path, body in list(self.code.values()):
            self.dependencies(body)

    def symbol(self, name):
        return name if name in self.public else self.prefix + name

    def dependencies(self, body):
        for name in re.findall(r"\{(\w+)\}", body):
            if name in self.tables:
                continue
            if name.isupper():
                path = "src/consts/" + name.lower() + ".rs"
                text = self.files[path]
                payload = bytes.fromhex("".join(re.findall(r"\\x([0-9a-f]{2})", text)))
                if f"{name}: Table<{len(payload)}>" not in text:
                    raise ValueError(f"{name}: unexpected constant table layout")
                self.constants[name] = payload
            else:
                self.function(name)

    def function(self, name):
        if name in self.code:
            return
        path = "src/internal/" + name + ".rs"
        if path not in self.files:
            # Some public artifacts also serve as internal subroutines.
            path = "src/" + name[3:] + ".rs"
            if name == "vg_mcdt_enter":
                path = "src/mcdt.rs"
        body = dict(functions(self.files[path]))[name]
        self.code[name] = path, body
        self.dependencies(body)

    def table(self, name):
        text = self.files["src/fn_tables/" + name.lower() + ".rs"]
        check_features(name, text)
        functions = re.findall(r"::(\w+) as \*const", text)
        data = list(map(int, re.search(r"    data: \[(.+)\]", text)[1].split(", ")))
        if (len(functions), len(data)) not in [(3, 3), (5, 6)]:
            raise ValueError(f"unexpected function table {name}")
        for function in functions:
            self.function(function)
        self.tables[name] = functions, data
        getter = "rattle_crypto_" + name.lower()
        self.public.append(getter)
        self.code[getter] = "table address", "lea rax, [rip + {" + name + "}]\nret"

    def source(self, *, split=False, checkout=None):
        yield f"# Generated from {PACKAGE} by vendor/import_groups.py. See vendor/LICENSE."
        yield ".intel_syntax noprefix"
        yield ".text"
        for name, (path, body) in self.code.items():
            if checkout is not None and path != "table address":
                body = listing(checkout, path, name, body)
            symbol = self.symbol(name)
            yield f"\n# {path}  {name}"
            yield ".p2align 6"
            if name in self.public:
                yield ".globl " + symbol
                yield ".hidden " + symbol
            yield f".type {symbol}, @function"
            yield symbol + ":"
            for line in body.splitlines():
                if split and line.startswith('.base64 "'):
                    value = line.split('"')[1]
                    for i in range(0, len(value), 120):
                        yield f'.base64 "{value[i:i+120]}"'
                else:
                    yield re.sub(r"\{(\w+)\}", lambda m: self.symbol(m[1]), line)
            yield f".size {symbol}, . - {symbol}"
        yield "\n.section .rodata"
        for name, data in self.constants.items():
            symbol = self.symbol(name)
            yield f".p2align 6\n.type {symbol}, @object\n{symbol}:"
            for i in range(0, len(data), 90):
                yield '.base64 "' + base64.b64encode(data[i : i + 90]).decode() + '"'
            yield f".size {symbol}, . - {symbol}"
        if self.tables:
            yield '\n.section .data.rel.ro,"aw",@progbits'
        for name, (functions, data) in self.tables.items():
            symbol = self.symbol(name)
            yield f".p2align 3\n.type {symbol}, @object\n{symbol}:"
            yield ".quad " + ", ".join(map(self.symbol, functions))
            yield ".quad " + ", ".join(map(str, data))
            yield f".size {symbol}, . - {symbol}"
        yield '\n.section .note.GNU-stack,"",@progbits\n'

    def manifest(self, path):
        elf = Symbols(path)
        relocs = subprocess.check_output(["objdump", "-r", "-j", ".text", path], text=True)
        offsets = [int(x, 16) for x in re.findall(r"^([0-9a-f]{16})\s+R_", relocs, re.M)]
        funcs = {}
        for name, (_, body) in self.code.items():
            symbol = self.symbol(name)
            start = elf.address(symbol)
            targets = [self.symbol(x) for x in re.findall(r"\{(\w+)\}", body) if x.isupper()]
            addresses = [x - start for x in offsets if start <= x < start + len(elf.body(symbol))]
            if len(addresses) != len(targets):
                raise ValueError(f"unexpected references in {name}: {addresses}, {targets}")
            funcs[symbol] = [start, elf.digest(symbol, []), list(zip(addresses, targets))]
        return {
            "imports": self.public,
            "code": funcs,
            "constants": {
                self.symbol(name): hashlib.sha256(data).hexdigest()
                for name, data in self.constants.items()
            },
            "tables": {
                self.symbol(name): [list(map(self.symbol, fn)), data]
                for name, (fn, data) in self.tables.items()
            },
        }


def refresh(checkout, archive):
    files = release(archive)
    for group, entries in GROUPS.items():
        print("Generating", group, flush=True)
        g = Group(group, files, entries)
        # The reference goes straight to Clang with the original .base64
        # operands. The checked-in form splits long lines for readability.
        reference = "\n".join(g.source())
        source = "\n".join(g.source(split=True))
        with tempfile.TemporaryDirectory() as tmp:
            obj = Path(tmp) / f"{group}.o"
            assemble(reference, obj)
            manifest = g.manifest(obj)
            readable = "\n".join(g.source(checkout=checkout))
            assemble(readable, obj)
            if g.manifest(obj) != manifest:
                raise ValueError(f"readable listing differs from release for {group}")
            expanded = io.StringIO()
            expand(io.StringIO(source), expanded)
            assemble(expanded.getvalue(), obj)
            if g.manifest(obj) != manifest:
                raise ValueError(f"byte expansion differs from release for {group}")
        if group in ("common", "sha2", "hashes"):
            (HERE / (group + ".s")).write_text(expanded.getvalue())
        else:
            (HERE / (group + ".asm")).write_text(source)
        (HERE / (group + ".json")).write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    refresh(*sys.argv[1:])
