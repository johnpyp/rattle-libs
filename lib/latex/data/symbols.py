"""Update the checked-in KaTeX command table from a pinned local symbols.ts."""

import argparse
import hashlib
import json
from pathlib import Path
import re

# https://github.com/KaTeX/KaTeX/blob/v0.19.1/src/symbols.ts
SHA256 = "88bf41a79569d9c860292049e897cbd12019dd43f7e3e0044e39ca5deb356b84"
OUT = Path(__file__).resolve().parents[1] / "src" / "symbols.tsv"
ENTRY = re.compile(r'^defineSymbol\(math, \w+, (\w+), (".*?"), (".*?")[,)]', re.M)


def generate(source: bytes) -> str:
    if hashlib.sha256(source).hexdigest() != SHA256:
        raise ValueError("Expected KaTeX v0.19.1 src/symbols.ts")
    records = {}
    for group, value, command in ENTRY.findall(source.decode()):
        name, text = json.loads(command), json.loads(value)
        if not name.startswith("\\") or name.startswith("\\@"):
            continue
        if group in ("spacing", "accent"):
            continue
        if len(text) != 1 or text.isspace() or any(c in name for c in "\n\t"):
            raise ValueError(name)
        records[name[1:]] = f"{text}\t{group}"
    return "".join(f"{name}\t{records[name]}\n" for name in sorted(records))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    result = generate(args.source.read_bytes())
    if args.check:
        if OUT.read_text() != result:
            raise SystemExit("Regenerate src/symbols.tsv")
    else:
        OUT.write_text(result)
