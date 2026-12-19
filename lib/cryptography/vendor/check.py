"""Compare a linked Rattle harness with the release templates and tables."""

import hashlib
import json
from pathlib import Path
import subprocess
import sys

from elf import Symbols
from verify import API, fingerprint


def check_group(elf, path, group):
    code = group["code"]
    base = elf.address(next(iter(code)))
    if base % 64:
        raise ValueError("invalid function alignment")
    for name, (position, expected, references) in code.items():
        if elf.address(name) != base + position or elf.digest(name, references) != expected:
            raise ValueError(f"code for {name} differs from release")
    for name, expected in group["constants"].items():
        if elf.address(name) % 64 or hashlib.sha256(elf.body(name)).hexdigest() != expected:
            raise ValueError(f"constant table {name} differs from release")
    for name, (functions, data) in group["tables"].items():
        elf.check_table(name, functions, data, path)


def check(path, imports, *manifests):
    expected = {"rattle_crypto_cpu_features"}
    groups = []
    for manifest in map(Path, manifests):
        if manifest.suffix == ".sha256":
            expected.update(API)
            if fingerprint(path, linked=True) != manifest.read_text():
                raise ValueError("linked SHA-256 code or constants differ from release")
        else:
            group = json.loads(manifest.read_text())
            groups.append(group)
            expected.update(group["imports"])
    names = subprocess.check_output(["nm", "-u", imports], text=True)
    imported = {line.split()[-1] for line in names.splitlines() if line.strip()}
    direct = {name for name in imported if name.startswith(("vg_", "rattle_vg_", "rattle_crypto_"))}
    if direct != expected:
        raise ValueError(f"unexpected Rattle import set, difference {direct ^ expected}")
    elf = Symbols(path)
    for group in groups:
        check_group(elf, path, group)


if __name__ == "__main__":
    check(*sys.argv[1:])
