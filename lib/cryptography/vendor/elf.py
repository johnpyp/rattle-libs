"""Read x86-64 symbols and relocations in the example and production ELF objects."""

from pathlib import Path
import hashlib
import subprocess


class Symbols:
    def __init__(self, path):
        self.raw = Path(path).read_bytes()
        self.sections = {}
        self.symbols = {}
        text = subprocess.check_output(["objdump", "-ht", path], text=True)
        for line in text.splitlines():
            f = line.split()
            if len(f) < 6:
                continue
            if f[1] in (".text", ".rodata", ".data.rel.ro"):
                self.sections[f[1]] = int(f[5], 16) - int(f[3], 16)
            elif f[3] in self.sections and f[2] in ("F", "O"):
                self.symbols[f[-1]] = (int(f[0], 16), int(f[4], 16), f[3])

    def address(self, name):
        return self.symbols[name][0]

    def body(self, name):
        address, size, section = self.symbols[name]
        start = self.sections[section] + address
        if not size:
            raise ValueError("symbol of unknown size " + name)
        return self.raw[start : start + size]

    def digest(self, name, relocations):
        data = bytearray(self.body(name))
        for offset, target in relocations:
            relative = int.from_bytes(data[offset : offset + 4], "little", signed=True)
            if self.address(name) + offset + 4 + relative != self.address(target):
                raise ValueError(f"{name}: wrong reference to {target}")
            data[offset : offset + 4] = bytes(4)
        return hashlib.sha256(data).hexdigest()

    def check_table(self, name, functions, data, path):
        """Validate the loaded function pointers as well as the static words."""
        start = self.address(name)
        pointers = [self.address(fn) for fn in functions]
        table = b"".join(word.to_bytes(8, "little") for word in pointers + data)
        if start % 8 or self.symbols[name][2] != ".data.rel.ro" or self.body(name) != table:
            raise ValueError(f"function table {name} differs from release")

        headers = subprocess.check_output(["readelf", "-hlrW", path], text=True)
        covered = False
        pie = False
        relocated = {}
        for line in headers.splitlines():
            fields = line.split()
            if not fields:
                continue
            if fields[0] == "Type:":
                pie = fields[1] == "DYN"
            elif fields[0] == "GNU_RELRO":
                base, size = int(fields[2], 16), int(fields[5], 16)
                covered |= base <= start and start + len(table) <= base + size
            elif len(fields) >= 4 and fields[2].startswith("R_X86_64_"):
                offset = int(fields[0], 16) - start
                if 0 <= offset < len(table):
                    if fields[2] != "R_X86_64_RELATIVE" or offset in relocated:
                        raise ValueError(f"unexpected relocation in {name}")
                    relocated[offset] = int(fields[3], 16)
        expected = {8 * i: address for i, address in enumerate(pointers)} if pie else {}
        if relocated != expected or not covered:
            raise ValueError(f"unexpected loader mapping for {name}")
