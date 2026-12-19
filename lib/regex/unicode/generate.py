"""Regenerate the offline Rattle tables from the pinned regex-syntax crate."""

import argparse
import ast
import hashlib
from pathlib import Path
import re
import tarfile

VERSION = "0.8.12"
SHA256 = "d902046e6a28a1e4c3cab97258a0ce11e994903f01c2d97a9447a0b3df85f4f6"
HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "src" / "unicode"
FIELDS = ("Age", "General_Category", "Grapheme_Cluster_Break", "Script",
          "Script_Extensions", "Sentence_Break", "Word_Break")
CHAR = r"'(?:\\u\{[0-9a-fA-F]+\}|\\x[0-9a-fA-F]{2}|\\.|[^'\\])'"
TABLE = re.compile(r"pub const (\w+): [^=]+?=\s*&\[(.*?)\];", re.S)
PAIR = re.compile(rf"\(({CHAR}), ({CHAR})\)")
ALIAS = re.compile(r'\("([^"]+)", "([^"]+)"\)')


def code(char):
    if char.startswith("'\\u{"):
        return int(char[4:-2], 16)
    return ord(ast.literal_eval(char))


def coalesce(intervals):
    """Merge adjacent intervals and split around surrogate code points."""
    merged = []
    for lo, hi in sorted(intervals):
        if merged and merged[-1][1] + 1 >= lo:
            merged[-1] = merged[-1][0], max(merged[-1][1], hi)
        else:
            merged.append((lo, hi))
    return tuple((max(a, lo), min(b, hi)) for a, b in merged
                 for lo, hi in [(0, 0xD7FF), (0xE000, 0x10FFFF)]
                 if max(a, lo) <= min(b, hi))


def read_sets(source):
    tables = dict(TABLE.findall(source))
    names = re.findall(r'\("(\w+)", (\w+)\)', tables.pop("BY_NAME", ""))
    classes = {}
    for name, body in tables.items():
        assert not PAIR.sub("", body).replace(",", "").strip(), name
        classes[name] = coalesce((code(lo), code(hi)) for lo, hi in PAIR.findall(body))
    if not names:
        return classes
    assert set(classes) == {name for _, name in names}
    return {key: classes[name] for key, name in names}


def read_folds(source):
    atom = re.compile(rf"\(({CHAR}), &\[([^]]+)\]\)")
    records = dict(TABLE.findall(source))["CASE_FOLDING_SIMPLE"]
    assert not atom.sub("", records).replace(",", "").strip()
    folds = sorted((code(c), code(d)) for c, rest in atom.findall(records)
                   for d in re.findall(CHAR, rest))
    # Each equivalence class is complete, so the runtime needs only one pass.
    peers = {}
    for c, d in folds:
        peers.setdefault(c, {c}).add(d)
    assert all(peers[c] == peers[d] for c, d in folds)
    return folds


def classes(read):
    values = dict(re.findall(r'"(\w+)",\s*&\[(.*?)\]', read("property_values"), re.S))
    assert set(values) == set(FIELDS)
    aliases = {prop: dict(ALIAS.findall(body)) for prop, body in values.items()}
    tables = {prop: read_sets(read(prop.lower().replace("extensions", "extension")))
              for prop in FIELDS}

    # Age=N includes every code point assigned in N or an earlier version.
    ages = tables["Age"]
    prior = ()
    for name in sorted(ages, key=lambda s: tuple(map(int, s[1:].split("_")))):
        prior = ages[name] = coalesce(prior + ages[name])

    categories = tables["General_Category"]
    missing = categories["Unassigned"]
    categories["Assigned"] = coalesce((a + 1, b - 1) for a, b in zip(
        [-1] + [hi for _, hi in missing], [lo for lo, _ in missing] + [0x110000]))
    categories["ASCII"] = ((0, 127),)
    categories["Any"] = coalesce([(0, 0x10FFFF)])
    aliases["General_Category"].update(ascii="ASCII", assigned="Assigned", any="Any")

    props = dict(ALIAS.findall(read("property_names")))
    bools = read_sets(read("property_bool"))
    bools["Decimal_Number"] = categories["Decimal_Number"]
    result = {}
    for alias, prop in props.items():
        result[alias + "="] = None  # recognized property namespace
        if prop in bools:
            result[alias] = bools[prop]
        if prop in tables:
            for value, name in aliases[prop].items():
                if name in tables[prop]:
                    result[f"{alias}={value}"] = tables[prop][name]

    # Flat names prefer properties, then categories, then scripts. The
    # ambiguous cf, sc and lc spellings are categories by explicit exception.
    for prop in ("General_Category", "Script"):
        for alias, name in aliases[prop].items():
            if alias in props and alias not in ("cf", "sc", "lc"):
                continue
            # Keep unsupported values such as Surrogate for diagnostics.
            result.setdefault(alias, tables[prop].get(name))
    return result


def format_ranges(intervals):
    """Each hex gap starts after the previous range, plus an optional extent."""
    cursor, parts = 0, []
    for start, end in intervals:
        assert cursor <= start <= end <= 0x10FFFF
        extent = "" if end == start else f"+{end - start:x}"
        parts.append(f"{start - cursor:x}{extent}")
        cursor = end + 1
    return " ".join(parts)


def generate(source):
    def fetch(path):
        return source.extractfile(f"regex-syntax-{VERSION}/{path}").read().decode("utf-8")

    def read(key):
        return fetch(f"src/unicode_tables/{key}.rs")

    # Resolve aliases and deduplicate identical sets ahead of time.
    offsets, sets, index = {}, "", []
    for key, intervals in sorted(classes(read).items()):
        if intervals is None:
            index.append(f"{key} -")
            continue
        if intervals not in offsets:
            offsets[intervals] = len(sets)
            sets += format_ranges(intervals) + "\n"
        index.append(f"{key} {offsets[intervals]}")

    words = read_sets(read("perl_word"))["PERL_WORD"]
    folds = read_folds(read("case_folding_simple"))
    hot = ["#![dialect(Rust)]", "", "// Generated by ../../unicode/generate.py.",
           "// Unicode 16.0.0. See ../../unicode/ for notices and source."]
    for table, pairs in (("WORD", words), ("FOLD", folds)):
        hot.extend(["", f"pub(super) const {table}: &[(u32, u32)] = &["])
        for i in range(0, len(pairs), 5):
            hot.append("    " + " ".join(f"({a}, {b})," for a, b in pairs[i:i+5]))
        hot.append("];")
    return {
        HERE / "LICENSE-MIT": fetch("LICENSE-MIT"),
        HERE / "LICENSE-UNICODE": fetch("src/unicode_tables/LICENSE-UNICODE"),
        OUT / "index.txt": "\n".join(index) + "\n",
        OUT / "sets.txt": sets,
        OUT / "fast.rt": "\n".join(hot) + "\n",
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help=f"regex-syntax-{VERSION}.crate")
    parser.add_argument("--check", action="store_true", help="Fail on stale output.")
    args = parser.parse_args()
    if hashlib.sha256(args.archive.read_bytes()).hexdigest() != SHA256:
        raise SystemExit("Source checksum mismatch. Use the exact regex-syntax release.")
    with tarfile.open(args.archive) as source:
        files = generate(source)
    for path, body in files.items():
        data = body.encode("utf-8")
        if args.check:
            if not path.exists() or data != path.read_bytes():
                raise SystemExit(f"Stale generated file: {path}")
        else:
            path.parent.mkdir(exist_ok=True)
            path.write_bytes(data)
        print(f"{path.name:<16} {len(data):>7} bytes")


if __name__ == "__main__":
    main()
