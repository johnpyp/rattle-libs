"""Check the assembled SHA-256 routines in a linked Rattle executable."""

from pathlib import Path
import subprocess
import sys

from elf import Symbols

VARIANTS = ("shani", "avx2")
API = ["vg_sha256_init"] + [
    f"vg_sha256_{operation}_{variant}"
    for variant in VARIANTS
    for operation in ("update", "finalize", "digest")
]
INTERNAL = [f"vg_sha256_compress_{variant}" for variant in VARIANTS]
TABLE = "VG_SHA256_SHANI_K"


def fingerprint(path, *, linked):
    """Use the real ELF symbols, excluding padding and Rattle's own import stubs."""
    elf = Symbols(path)
    result = []
    for name in API + INTERNAL + [TABLE]:
        address = elf.address(name)
        if address % 64:
            raise ValueError(f"invalid alignment for {name}")
        # Only a RIP-relative LEA of the constant table needs relocation.
        refs = [(3, TABLE)] if name == "vg_sha256_compress_shani" and linked else []
        position = "-" if name == TABLE else str(address - elf.address(API[0]))
        result.append(f"{elf.digest(name, refs)}  {position:>5}  {name}\n")
    return "".join(result)


def check(executable, imports, manifest):
    symbols = subprocess.check_output(["nm", "-u", imports], text=True)
    imported = {line.split()[-1] for line in symbols.splitlines() if line.strip()}
    if {name for name in imported if name.startswith("vg_sha256_")} != set(API):
        raise ValueError("the Rattle import object must call the public assembly symbols directly")
    if fingerprint(executable, linked=True) != Path(manifest).read_text():
        raise ValueError("linked SHA-256 code or constants differ from the release")
    subprocess.run([executable], check=True)


if __name__ == "__main__":
    check(*sys.argv[1:])
