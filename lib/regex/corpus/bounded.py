"""Compare the bounded engine with Python re on shared leftmost-first syntax."""

import itertools
import json
import re
import subprocess
import sys


def expressions():
    for atom in ["a", ".", "[ab]", "a?", "a+", "a+?", "a*", "(?:a|ab)", "(?:ab|a)"]:
        yield rf"({atom})\1"
        yield rf"(?P<x>{atom}):?(?P=x)"
        yield rf"(?P<x>{atom})(?i:(?P=x))"
        yield rf"(?=({atom}))a*\1"
        yield rf"(?!({atom})b)({atom})(?!a)"
        yield rf"(?:(?=({atom}))b|a)({atom})"
        yield rf"(?<=([ab]))({atom})(?=([ab]))"
        yield rf"(?<!a)({atom})(?!b)"
        yield rf"(?:(a)|({atom})){{1,3}}?\2"
        yield rf"(?:(a)|({atom}))+\1"
        yield rf"(?>(?:{atom})+)b"
        yield rf"(?:{atom})++b"
    yield from [
        r"(?=(a+))a*b\1",
        r"(?!(?=(a))b)(?P<word>\w+)(?P=word)",
        r"(?<!:)(?P<word>\w+) (?P=word)(?=!)",
        r"(?<=(ab))(?=(cd))",
        r"(?<=a(?=b))b",
        r"(?i:(a|é|σ|k)\1)",
        r"(?i:(é|σ|k)+)(?i:\1)",
        r"(?=.(?=.(.)))(?P<x>.)(?P=x)",
        r"(?m:^)(?=(\w+))\w+",
    ]


def subjects():
    for n in range(6):
        for word in itertools.product("ab", repeat=n):
            yield "".join(word)
    yield from [
        "A:a", "aa:aa", "aAa", "a\na", "cc\nabc", "abcd", "yes yes!",
        "éÉ", "éé", "ÉÉ", "σσ", "σς", "Σσ", "kK", "Kk", "KKk",
        "a🌳🌳b", "🌳:🌳", "xxx x!", "eé é!", "ßß",
    ]


def cases():
    for expression in expressions():
        regex = re.compile(expression)
        for text in subjects():
            # Python re lowercases backreferences. Rattle's simple Unicode
            # fold additionally equates final sigma with sigma. The native
            # Unicode tests cover this dialect difference directly.
            if "ς" in text and "(?i:" in expression:
                continue
            offsets = [len(text[:i].encode()) for i in range(len(text) + 1)]
            for start in {0, len(text) // 2, len(text)}:
                result = regex.search(text, start)
                expected = [] if result is None else [
                    [] if a < 0 else [offsets[a], offsets[b]] for a, b in result.regs
                ]
                yield expression, offsets[start], text, expected


def main():
    tests = list(cases())
    request = "".join(
        f"{expression}\t{offset}\t{text.encode().hex()}\n"
        for expression, offset, text, _ in tests
    )
    result = subprocess.run(
        [sys.argv[1]], text=True, input=request, stdout=subprocess.PIPE, timeout=45, check=True
    )
    actual = result.stdout.splitlines()
    assert len(actual) == len(tests), (len(actual), len(tests))
    failures = [
        (pattern, offset, text, expected, output)
        for (pattern, offset, text, expected), output in zip(tests, actual)
        if json.loads(output) != expected
    ]
    assert not failures, (len(failures), failures[:5], failures[-5:])
    print(f"{len(tests)} bounded searches and capture sets agree")


if __name__ == "__main__":
    main()
