"""Build a compact table of fully qualified Unicode emoji and shortcode aliases."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import unicodedata
from urllib.request import urlopen

TABLE = Path(__file__).resolve().parents[1] / "src" / "catalog.txt"
UNICODE = (
    "https://www.unicode.org/Public/18.0.0/emoji/emoji-test.txt",
    "8f3735cda1f92a779d78af67cf86066bb1f07143dc22f2ac29394d9bc57ab21a",
)
GEMOJI = (
    "https://raw.githubusercontent.com/github/gemoji/v4.1.0/db/emoji.json",
    "b174ae2aeb321b52f64adb9ff412f966a7f338839d780784dd15dcad702c2dd6",
)


def source(spec, directory):
    url, digest = spec
    if directory:
        data = (directory / url.rsplit("/", 1)[1]).read_bytes()
    else:
        with urlopen(url, timeout=30) as response:
            data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"unexpected content from {url}")
    return data.decode("utf-8")


def shortcode(name):
    name = name.replace("#", "hash").replace("*", "asterisk").replace("&", " and ")
    plain = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", plain.lower()).strip("_")


def table(directory):
    aliases = {item["emoji"]: item["aliases"] for item in json.loads(source(GEMOJI, directory))}
    reserved = {code for names in aliases.values() for code in names}
    seen = set()
    for line in source(UNICODE, directory).splitlines():
        match = re.search(r"; (?:fully-qualified|component) +# (\S+) E[0-9.]+ (.*)", line)
        if not match:
            continue
        glyph, name = match.groups()
        codes = aliases.pop(glyph, [])
        # Conventional :dog: is 🐶. Unicode's "dog" (🐕) already has :dog2:.
        code = shortcode(name)
        if code not in reserved:
            codes.append(code)
        assert codes and glyph not in seen
        seen.add(glyph)
        yield " ".join([glyph, *codes]) + "\n"
    assert not aliases and len(seen) == 3972


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--source", type=Path, help="directory with both pinned input files")
    args = parser.parse_args()
    data = "".join(table(args.source)).encode("utf-8")
    if args.check:
        if TABLE.read_bytes() != data:
            raise SystemExit(f"{TABLE} differs from pinned sources")
    else:
        TABLE.write_bytes(data)


if __name__ == "__main__":
    main()
