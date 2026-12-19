"""Compare the public Rattle APIs to rust-lang/regex's TOML corpus.

Run with an unpacked regex 1.13.2 testdata directory. Use the same cases
as tests/lib.rs. The owned probe also exercises search spans and explicit
anchors in a second pass outside the upstream public API suite.
"""

from __future__ import annotations

import argparse
import codecs
import collections
import json
from pathlib import Path
import subprocess
import tomllib


def cases(directory: Path):
    for path in sorted(directory.rglob("*.toml")):
        if path.stem == "regex-lite":
            continue
        for test in tomllib.loads(path.read_text())["test"]:
            label = f"{path.stem}/{test['name']}"
            hay = test["haystack"].encode()
            term = test.get("line-terminator", "\n").encode()
            if test.get("unescape"):
                hay = codecs.escape_decode(hay)[0]
                term = codecs.escape_decode(term)[0]
            assert len(term) == 1, (label, term)
            patterns = test["regex"]
            if isinstance(patterns, str):
                patterns = [patterns]
            bounds = test.get("bounds", [0, len(hay)])
            if isinstance(bounds, dict):
                bounds = [bounds["start"], bounds["end"]]
            kind = test.get("match-kind", "leftmost-first")
            search = test.get("search-kind", "leftmost")
            anchored = test.get("anchored", False)
            limit = test.get("match-limit", 2**63 - 1)
            bounded = bounds != [0, len(hay)]
            mode = "text" if test.get("utf8", True) else "bytes"
            flags = mode[0] + ("u" if test.get("unicode", True) else "")
            if test.get("case-insensitive"):
                flags += "i"
            if kind == "all" and search == "overlapping" and not anchored and not bounded:
                flags += "s"
                mode += "/set"
                expected = sorted({m["id"] if isinstance(m, dict) else 0 for m in test["matches"]})
            elif kind == "leftmost-first" and search == "leftmost" and len(patterns) == 1:
                if bounded or (anchored and limit != 1):
                    mode = "extra/" + mode
                if anchored:
                    flags += "a"
                expected = []
                for item in test["matches"]:
                    if isinstance(item, dict):
                        assert item["id"] == 0
                        item = item.get("span", item.get("spans"))
                    expected.append([item] if isinstance(item[0], int) else item)
            else:
                yield label, "other automata modes", "", None
                continue
            if not test.get("compiles", True):
                expected = None
            request = "\t".join(map(str, [
                flags, term[0], limit, *bounds, hay.hex(), *(p.encode().hex() for p in patterns),
            ]))
            yield label, mode, request, expected


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("testdata", type=Path)
    args.add_argument("--bin", type=Path, default=Path("bazel-bin/lib/regex/corpus/check"))
    opts = args.parse_args()
    suite = list(cases(opts.testdata))
    counts = collections.Counter(mode for _, mode, _, _ in suite)
    tests = [case for case in suite if case[2]]
    assert tests, "No corpus files found"
    data = "".join(request + "\n" for _, _, request, _ in tests)
    result = subprocess.run([opts.bin], input=data, text=True, stdout=subprocess.PIPE, timeout=120)
    lines = result.stdout.splitlines()
    failures = 0
    for (name, _, request, expected), line in zip(tests, lines):
        actual = None if line.startswith("ERROR ") else json.loads(line)
        if actual != expected:
            failures += 1
            if failures <= 20:
                print(f"FAIL {name}: expected {str(expected)[:220]}, got {line[:220]}. Request {request[:180]}")
    if len(lines) != len(tests):
        raise SystemExit(f"Stopped after {len(lines)} of {len(tests)} cases, next {tests[len(lines):len(lines)+1]}")
    result.check_returncode()
    print(dict(counts))
    print(f"{len(tests) - failures}/{len(tests)} cases passed")
    raise SystemExit(bool(failures))


if __name__ == "__main__":
    main()
