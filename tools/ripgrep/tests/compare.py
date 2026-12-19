"""Reproducible command comparisons against a separate ripgrep 16 installation.

This is an exploratory report. A mismatch calls for inspection, including when
the reference release panics. Use --strict to fail on the first difference.
"""

import argparse
from collections import Counter
import json
from pathlib import Path
import random
import re
import resource
import shlex
import subprocess
from tempfile import TemporaryDirectory


INPUTS = [
    b"top\nfoo\nFoo Foo\nbarfoo foo\nbar\nfoobar\nbaz\n\nend\n",
    "Žebra\nfoo Café foo\nbar\nπ foo CAFÉ\n🦆\nfoo\n".encode(),
    b"foo\r\nbar\r\nfoobar\r\nfoo foo\r\n\nfoo",
    b"foo\nbar\nfoobar\nfoo foo\n\nfoo",
    b"foo\nbar\0foobar\nfoo\0foo\n\nfoo",
    b"first\nfoo\xffbar\nhello\xff\nfoo\n",
    b"\n\n\n", b"", b"x" * 300 + b"foo foo\nbar\nfoo", b"foo\n" * 500 + b"end\n",
]

PATTERNS = [
    "foo", "foo|bar", "[a-z]+", "f.o", r"\bfoo\b", r"foo\w*", "o+", "^foo$",
    r"\w+", r"foo\S*", r"foo\D*", "(foo)(bar)?", "^", "foo.*bar", r"\s+",
    "(?i)foo", "é", r"[\pL]+", "foo?", "o?", "(?P<a>f)o{2}", "[a-z]*",
    "foo.*", "^foo.*$", "^$", "foo|", "", r"\Afoo", "(foo|b.r)+",
]

# Cross each bounded expression with the same output and search controls.
# Use -P, the common spelling understood by both executables.
BOUNDED = [
    (r"(?<=call\()([a-z]+)\)", b"call(yes) skip(no) call(abc)\n"),
    (r"(?<!pre-)item(?!-id)", b"pre-item item item-id item\n"),
    (r"(?<word>\w+)\s+\k<word>", "lune lune lune\n東京 東京\n".encode()),
    (r"(?P<index>[a-f]+):(?P=index)", b"ab:ab ab:cd\n"),
    (r"(ab)\1", b"abab aba ba aba\n"),
    (r"\b([a-z]+)\s+\1\b", b"foo foo bar baz bar\n"),
    (r"(?>a|ab)c", b"ac abc aac\n"),
    (r"a++b", b"aaab aabb\n"),
    (r"key=\K\w+", b"key=blue key=red\n"),
    (r"(?<=\d{3})[a-z]", b"123abc 456def 21g\n"),
    (r"(?<=tag=)(\w+)(?=,)", b"tag=ok, tag=ignored\n"),
    (r"(?<!\w)cat(?!\w)", b"Cat cats a_cat cat cat:\n"),
    (r"(?<=:)\w+", "id:café id:ǅelta id:大阪\n".encode()),
    (r"(?i)([A-Z]+)-\1", b"test-TEST X-x\n"),
    (r"(a)?b\1", b"aba b abba\n"),
    (r"(?m)^(?!skip)\w+", b"skip\nline\nname\n"),
    (r"(?P<name>\w+)(?=::)", b"blue::ok a::b red\n"),
    (r"(?<=[(])(?:[^)]*)", b"x(foo) y(bar) z(quux)\n"),
    (r"(?:ab|cd){1,3}+(?=x)", b"ababcdx ax cdx\n"),
    (r"(?<=foo )bar(?=!)", b"foo bar! foo bar.\n"),
]

BOUNDED_FLAGS = [
    [], ["-nbo"], ["-i", "-o"], ["-c"], ["-r", "<$0>"],
    ["-o", "-r", "[$1]"], ["-Uo"], ["--no-unicode", "-o"], ["--color=always", "-n"],
]

# Each axis is independent. Duplicates give common cases more weight.
AXES = [
    ["", "-i", "-S", "-F", "-w", "-x", "-U", "-U --multiline-dotall", "-v", "-v",
     "--no-unicode", "-v -U"],
    ["", "-p", "-n", "-b", "-H", "--column", "-N", "--column -N", "-n -H -b"],
    ["", "-o", "--vimgrep", "-r '$1 XX'", "-r XX", "--trim", "--max-columns=10",
     "--max-columns=8 --max-columns-preview", "-c", "--count-matches", "-l",
     "--files-without-match", "--json", "--stats", "--quiet", "--color=always"],
    ["", "", "--crlf", "--null-data", "--stop-on-nonmatch", "--passthru", "-C1", "-A2",
     "-B1", "-C1 -m1", "-m2"],
    ["", "", "--no-mmap", "--mmap", "--max-bytes=12", "--no-encoding"],
    ["", "-P", ""],
]


def cases(count, seed):
    rng = random.Random(seed)
    for _ in range(count):
        flags = [flag for axis in AXES for flag in shlex.split(rng.choice(axis))]
        yield [*flags, "-e", rng.choice(PATTERNS), str(rng.randrange(len(INPUTS)))]


def normalized(out, args):
    if "--json" in args:
        rows = [json.loads(line) for line in out.splitlines()]
        for row in rows:
            data = row["data"]
            data.pop("elapsed_total", None)
            data.get("stats", {}).pop("elapsed", None)
        return rows
    if "--stats" in args:
        return re.sub(rb"[0-9]+\.[0-9]+ seconds", b"TIME seconds", out)
    return out


def execute(binary, args, work):
    result = subprocess.run(
        [binary, "--no-config", *args], cwd=work,
        env={"HOME": str(work), "PATH": "/usr/bin:/bin", "LC_ALL": "C.UTF-8"},
        stdin=subprocess.DEVNULL, capture_output=True, timeout=5,
    )
    return result.returncode, normalized(result.stdout, args), result.stderr


def compare(args, work):
    if args.bounded:
        inputs = [raw for _, raw in BOUNDED]
        vectors = (["-P", *flags, "-e", expression, str(i)]
                   for i, (expression, _) in enumerate(BOUNDED) for flags in BOUNDED_FLAGS)
    else:
        inputs, vectors = INPUTS, cases(args.cases, args.seed)
    for number, raw in enumerate(inputs):
        (work / str(number)).write_bytes(raw)
    results = Counter()
    for index, vector in enumerate(vectors):
        expected = execute(args.reference, vector, work)
        received = execute(args.candidate, vector, work)
        if received[0] < 0:
            kind = "candidate signal"
        elif expected[0] < 0:
            kind = "reference signal"
        elif expected[0] != received[0]:
            kind = "exit status"
        elif expected[1] != received[1]:
            kind = "stdout"
        elif expected[2] != received[2]:
            kind = "stderr"
        else:
            results["agree"] += 1
            continue
        results[kind] += 1
        if args.verbose or args.strict:
            print(f"case {index}, {kind}, {shlex.join(vector)}")
            print(f"  expected {repr(expected)[:250]}")
            print(f"  received {repr(received)[:250]}")
        if args.strict:
            raise SystemExit(1)
    selection = {"suite": "bounded"} if args.bounded else {"seed": args.seed}
    print(json.dumps({**selection, "cases": sum(results.values()), **results}, sort_keys=True))
    if results["candidate signal"]:
        raise SystemExit(1)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("reference", type=Path)
    suite = parser.add_mutually_exclusive_group()
    suite.add_argument("--cases", type=int, default=2500)
    suite.add_argument("--bounded", action="store_true",
                       help="compare the fixed lookaround and backreference suite with -P")
    parser.add_argument("--seed", type=int, default=17)
    parser.add_argument("--verbose", action="store_true")
    parser.add_argument("--strict", action="store_true")
    args = parser.parse_args()
    if args.cases < 1:
        parser.error("--cases must be positive")
    args.candidate = args.candidate.resolve()
    args.reference = args.reference.resolve()
    if args.candidate.samefile(args.reference):
        parser.error("Specify two different binaries.")
    # Some upstream versions abort for combinations of inverted context and
    # a match limit. Keep this separate from process exit status differences.
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    with TemporaryDirectory(prefix="rg-compare-") as directory:
        compare(args, Path(directory))


if __name__ == "__main__":
    main()
