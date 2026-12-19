"""Rebuild Unicode CLDR 48 root collation weights and decimal digit classes."""

import argparse
from hashlib import sha256
from pathlib import Path
import re
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parent / "src"
CLDR = "https://raw.githubusercontent.com/unicode-org/cldr/release-48/common/"
UCD = "https://www.unicode.org/Public/17.0.0/ucd/"
DATA = {
    "allkeys_CLDR.txt": (
        CLDR + "uca/allkeys_CLDR.txt",
        "f6f8961f6c51373bdc00b09fb61cc8c07bec4122bc4b8bcb50ff71c4b0901ab5",
    ),
    "UnicodeData.txt": (
        UCD + "UnicodeData.txt",
        "2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c",
    ),
}
WEIGHT = re.compile(r"\[([.*])([0-9A-F]+)\.([0-9A-F]+)\.([0-9A-F]+)\]")


def read(root, name):
    url, expected = DATA[name]
    if root is None:
        with urlopen(url, timeout=30) as response:
            raw = response.read()
    else:
        raw = (root / name).read_bytes()
    if sha256(raw).hexdigest() != expected:
        raise ValueError(f"Unexpected checksum for {name}")
    return raw.decode("utf-8").splitlines()


def table(name, values, bits):
    assert all(0 <= n < 1 << bits for n in values)
    lines = [f"pub(super) const {name}: &[u{bits}] = &["]
    width = bits // 4
    per_line = 96 // (width + 4)
    for offset in range(0, len(values), per_line):
        row = values[offset:offset + per_line]
        lines.append("    " + " ".join(f"0x{n:0{width}x}," for n in row))
    return "\n".join(lines + ["];"])


def pack(element):
    flag, *weights = element
    p, s, t = [int(value, 16) for value in weights]
    assert p < 1 << 16 and s < 1 << 9 and t < 1 << 5
    return ((flag == "*") << 30) | (p << 14) | (s << 5) | t


def load(root):
    records = {}
    for line in read(root, "allkeys_CLDR.txt"):
        row = line.partition("#")[0].strip()
        if not row or row.startswith("@"):
            continue
        key, weights = row.split(";")
        scalars = tuple(int(c, 16) for c in key.split())
        values = tuple(pack(m) for m in WEIGHT.findall(weights))
        assert len(scalars) <= 3 and scalars not in records
        assert 1 <= len(values) <= 31 and not WEIGHT.sub("", weights).strip()
        records[scalars] = values
    return records


def ranges(records):
    # Adjacent single-scalar entries often share all weights, or differ
    # only by successive primary weights. Never merge across a gap.
    group = []
    for code, values in sorted(records.items()):
        if len(code) != 1:
            continue
        c = code[0]
        if group and c == group[1] + 1:
            first, last, base, step = group
            if values == base and not step:
                group[1] = c
                continue
            if len(base) == 1 and (step or first == last) and values == (base[0] + ((c - first) << 14),):
                group[1], group[3] = c, True
                continue
        if group:
            yield group
        group = [c, c, values, False]
    if group:
        yield group


def generate(root):
    mapping = load(root)
    pool = []
    offsets = {}

    def index(values):
        if values not in offsets:
            offsets[values] = len(pool)
            pool.extend(values)
        at = offsets[values]
        assert at < 1 << 16
        return (at << 5) | len(values)

    singles, pairs, triples, positions = [], [], [], []
    for first, last, values, step in ranges(mapping):
        assert last - first < 1 << 12
        singles.append((first << 34) | ((last - first) << 22) | (step << 21) | index(values))
    for code, values in sorted(mapping.items()):
        if len(code) == 2:
            pairs.append((code[0] << 42) | (code[1] << 21) | index(values))
        elif len(code) == 3:
            triples.append((code[0] << 42) | (code[1] << 21) | code[2])
            positions.append(index(values))

    # UTS #10 Table 18 gives the implicit-weight bases. Keep assigned
    # ranges from UnicodeData rather than treating a whole plane as CJK.
    implicit = []
    decimals = {}
    for line in read(root, "UnicodeData.txt"):
        fields = line.split(";")
        scalar, name = int(fields[0], 16), fields[1]
        if name.startswith(("<CJK Ideograph", "<Tangut Ideograph")):
            if name.endswith("First>"):
                first = scalar
            else:
                assert name.endswith("Last>")
                if "Tangut" in name:
                    category = 0
                else:
                    category = 5 if "Extension" in name else 4
                implicit.append([first, scalar, category])
        for category, prefix in enumerate(("TANGUT COMPONENT-", "NUSHU CHARACTER-", "KHITAN SMALL SCRIPT CHARACTER-"), 1):
            if name.startswith(prefix):
                if implicit and implicit[-1][2] == category and implicit[-1][1] == scalar - 1:
                    implicit[-1][1] = scalar
                else:
                    implicit.append([scalar, scalar, category])
        if fields[6]:
            decimals[int(fields[0], 16)] = int(fields[6])
    zeros = [c for c, d in decimals.items() if d == 0]
    assert {c + d: d for c in zeros for d in range(10)} == decimals
    # One direct lookup for the overwhelmingly common ASCII case.
    ascii = [index(mapping[c,]) for c in range(128)]
    return "\n\n".join([
        '#![dialect(Rust)]',
        "// Generated by generate.py from CLDR 48 and Unicode 17.0.0. See LICENSE-UNICODE.",
        table("ASCII", ascii, 32),
        table("ZERO", zeros, 32),
        table("IMPLICIT", [(a << 24) | (b << 3) | i for a, b, i in implicit], 64),
        table("SINGLE", singles, 64),
        table("PAIR", pairs, 64),
        table("TRIPLE", triples, 64),
        table("TRIPLE_AT", positions, 32),
        table("ELEMENTS", pool, 32),
    ]) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    output = generate(args.directory).encode("ascii")
    path = ROOT / "data.rt"
    if args.check:
        if path.read_bytes() != output:
            raise SystemExit("data.rt is out of date")
    else:
        path.write_bytes(output)


if __name__ == "__main__":
    main()
