"""Check byte-for-byte output against ripgrep 16 using isolated files and pipes.

Run python3 examples/ripgrep/tests/printing.py bazel-bin/examples/ripgrep/rg /usr/bin/rg
to check 608 fixed cases and 5,000 seeded combinations. Use --cases 0 for only
the fixed set. The only variable fields are elapsed times. JSON whitespace,
field order, statistics, ANSI, OSC 8 links, stderr and exit status all count.
"""
import argparse
from pathlib import Path
import random
import re
import resource
import shlex
import subprocess
from tempfile import TemporaryDirectory


SAMPLES = [
    b"Miss\n  foo foobar\nfoofoo\nother\nnot it\nstuff\nfoo and Foo\n foo!",
    b"foo\r\n  foo foo\r\nabc\r\nfoo!\n",
    b"\nfoo\tfoo\nfoo\nno\nagain\n\n\nlast foo",
    b"foono\xffo\n \tfoo foo\n\xe2\x98\x83foo\n",
    b"left \0foo foo\0foo!\0",
    b"nothing\nelse",
    "Cafe\u0301👩🏽\u200d💻 foo 🇪🇸\nfoo👨\u200d✈️\n".encode(),
]
SOURCES = [None, "A %,.é.txt"]
FIXED = [
    "-nHb -C1 --column", "-nHob --column", "--vimgrep -b", "-o -c",
    "-c --include-zero", "-c -H -0", "-l -H -0", "--files-without-match -H -0",
    "--stats -v", "-H -n --heading -0", "-H --heading --null-data",
    "-n -I --column --crlf", "--null-data -b -H -n -C1",
    "-H -C1 -n --context-separator=++++ --field-match-separator=+ --field-context-separator=^",
    "--json", "--json --no-line-number", "--json --quiet --stats", "--json --quiet",
    "--json -v -C1", "--json -v -C1 -r XY", "-v --passthru -n --column",
    "-H --colors=match:fg:12 --colors=column:bg:red --color=always --column -b",
    "-nHb --column --color=always --colors=match:style:underline "
    "--colors=match:style:italic --colors=match:style:intense",
    "-H --color=always --colors=highlight:bg:green --column -C2",
    "-M5 --max-columns-preview", "-M5 --max-columns-preview --column",
    "-M5 --max-columns-preview -o", "-M5 -n --column --trim",
    "-nH -r $0/test", "-nHbo --column -r X", "-nHb --column -r $$",
    "-nHb --vimgrep -r XX", "-H -n -b --column -0 --color=always --hyperlink-format=vscode",
    "-H --heading --hyperlink-format=kitty --color=always --column",
    "--color=always -l --hyperlink-format=vscode",
    "--color=always -Hc --hyperlink-format=vscode -0",
]
MULTILINE = [
    "-n", "--column -H", "--color=always -H --column", "-nHb --vimgrep",
    "-obn --column", "-nH -M4 --max-columns-preview", "-c", "--count-matches",
    "--json", "--json -r $0!", "--color=always -H -r $2", "-o -nH -r $1",
    "-n -H -b --column --color=always -C1",
]
# Empty entries weight the common case of omitting the option.
CHOICES = [
    ["-n", "--column", "--column -N", "--no-column", ""],
    ["-Hb", "-I", "-b", "-H -0", "-H --heading", ""],
    ["--color=always", "--color=never", "--color=always --colors=match:none",
     "--color=always --colors=highlight:bg:red", ""],
    ["-o", "--vimgrep", "-v", "--json", "--stats", "-c", "--count-matches", "", ""],
    ["-C1", "--passthru", "-B1", "-A2", "", ""],
    ["-M3", "--max-columns-preview -M5", "--trim", "--max-columns-preview -M8 --trim", "", ""],
    ["-r $0!", "-r XX", "-r $1", "--replace=", "--replace=$1end", ""],
    ["--crlf", "--null-data", "-a", "", ""],
]


def cases(seed, count):
    for flags in FIXED:
        for sample in SAMPLES:
            for path in SOURCES:
                yield flags.split(), sample, "foo", path
    lines = b"a\nb xx b\nfoo\nbbabc\nccc\nfoo\nbbabc\nccc\n"
    for pattern in [r"foo\nb", r"(foo)\n(bb)", r"(?s)f.*?a", r"\n",
                    r"(?m)^", r"b.\n.", r"(?:^|\n)foo", r"foo|ba"]:
        for flags in MULTILINE:
            yield ["-U", *flags.split()], lines, pattern, None
    rng = random.Random(seed)
    patterns = ["foo", "o", "(fo+)", "fo+", "foo|Foo", "^", "$", "x*", "(f)(oo)"]
    for _ in range(count):
        flags = [arg for group in CHOICES for arg in rng.choice(group).split()]
        yield flags, rng.choice(SAMPLES), rng.choice(patterns), rng.choice(SOURCES)


def run(program, words, stdin, work):
    result = subprocess.run(
        [program, "--no-config", *words], cwd=work,
        env={"PATH": "/usr/bin:/bin", "HOME": str(work), "LC_ALL": "C.UTF-8"},
        input=stdin, stdin=subprocess.DEVNULL if stdin is None else None,
        capture_output=True, timeout=5,
    )
    data = result.stdout
    if "--stats" in words:
        data = re.sub(rb"\d+\.\d{6} seconds (spent searching|total)", rb"TIME seconds \1", data)
    if "--json" in words:
        data = re.sub(rb'"human":"\d+\.\d{6}s"', b'"human":"TIME"', data)
        data = re.sub(rb'"(nanos|secs)":\d+', rb'"\1":0', data)
    return result.returncode, data, result.stderr


def first_difference(expected, actual):
    if expected[0] != actual[0]:
        return f"exit status {expected[0]} vs {actual[0]}"
    for label, left, right in zip(("stdout", "stderr"), expected[1:], actual[1:]):
        if left == right:
            continue
        at = next((i for i, pair in enumerate(zip(left, right)) if pair[0] != pair[1]),
                  min(len(left), len(right)))
        fragment = slice(max(0, at - 20), at + 40)
        return f"{label} at {at}\n  expected {left[fragment]!r}\n  received {right[fragment]!r}"


def compare(args, work):
    mismatches = 0
    for index, (flags, sample, pattern, name) in enumerate(cases(args.seed, args.cases), 1):
        words = [*flags, "-e", pattern]
        stdin = sample
        if name is not None:
            (work / name).write_bytes(sample)
            words.append(name)
            stdin = None
        expected = run(args.reference, words, stdin, work)
        actual = run(args.candidate, words, stdin, work)
        if expected != actual or expected[0] not in (0, 1):
            mismatches += 1
            if mismatches <= 10:
                detail = first_difference(expected, actual) or f"invalid reference status {expected[0]}"
                print(f"case {index} {shlex.join(words)}\n  input {sample!r}\n  {detail}")
    print(f"{index - mismatches}/{index} printing cases match (seed {args.seed})")
    return int(mismatches != 0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("reference", type=Path)
    parser.add_argument("--cases", type=int, default=5000)
    parser.add_argument("--seed", type=int, default=73328)
    args = parser.parse_args()
    if args.cases < 0:
        parser.error("--cases must be zero or positive")
    args.candidate = args.candidate.resolve()
    args.reference = args.reference.resolve()
    if args.candidate.samefile(args.reference):
        parser.error("Specify two different binaries.")
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    with TemporaryDirectory(prefix="printer-") as dirname:
        return compare(args, Path(dirname))


if __name__ == "__main__":
    raise SystemExit(main())
