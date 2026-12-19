"""Extract static JS programs and literal results from PsychoScript's own tests.

The pinned files include adaptations of Test262. See test/test262/LICENSE.test262
in the checkout. Only the Rattle VM executes the extracted JavaScript. The
test modules and their assertion expressions are never evaluated.
"""

import hashlib
import json
import re

FILES = (
    "accessors",
    "classes",
    "constructor-test262",
    "for-await-test262",
    "generator-test262",
    "labeled-control-test262",
    "lexical-test262",
    "new-expression",
    "string-regexp-test262",
    "var-hoisting-test262",
)
SHA256 = "dcf512a78d9d7b32ddedd7ac520052ac4845caac515d2e69359baaa30b41d1d9"

# The source is one JSON string, a plain single-quoted string, or a template
# without escapes or substitutions. Match only the two audited helpers,
# expect(value(...)) and expect(await value(...)), with no host arguments.
QUOTED = r'"(?:[^"\\]|\\.)*"' + "|" + r"'[^'\\\n]*'"
ASSERTION = re.compile(
    r"^[ \t]*expect\(\s*(?:await\s+)?value\(\s*"
    rf"(?P<source>{QUOTED}|`[^`\\]*`)"
    r"\s*,?\s*\)\s*,?\s*\)\.to(?:Equal|Be)\(",
    re.MULTILINE,
)
# The string vectors use literal templates with just two escapes, a
# backslash or a backtick. Require a fixed record shape and bounded fields.
VECTOR = re.compile(
    r'^[ \t]+path: "[^"\n]+",\s*code:\s*`'
    r"(?P<source>(?:[^`\\]|\\[\\`]){1,4096})`,\s*"
    r"expected:\s*(?P<value>[\s\S]{1,32768}?)\n  \},",
    re.MULTILINE,
)
TOKEN = re.compile(
    rf"{QUOTED}|(?P<key>[A-Za-z_$][\w$]*|\d+)(?=\s*:)|true|false|null"
    r"|-?\d+(?:\.\d+)?(?:[Ee][+-]?\d+)?|[{}\[\]:,)]|\s+"
)


def expected(text, start):
    # Accept JSON with bare record keys, unescaped single-quoted strings
    # and trailing commas. Reject variables, calls and other expressions.
    tokens = []
    at = start
    while at - start < 32768:
        match = TOKEN.match(text, at)
        if not match:
            break
        token, at = match.group(), match.end()
        if token.isspace():
            continue
        if token in ("}", "]", ")") and tokens and tokens[-1] == ",":
            tokens.pop()
        if token == ")":
            return json.loads(" ".join(tokens))
        if token.startswith("'"):
            token = json.dumps(token[1:-1])
        elif match["key"] is not None:
            token = json.dumps(token)
        tokens.append(token)
    raise ValueError("Expected a bounded literal value")


def vectors(text):
    for match in VECTOR.finditer(text):
        if "${" in match["source"]:
            raise ValueError("String vector templates must be literal")
        source = re.sub(r"\\([\\`])", r"\1", match["source"])
        value = expected(match["value"] + ")", 0)
        line = text.count("\n", 0, match.start("source")) + 1
        yield dict(name=f"string-regexp-test262:{line}", source=source, value=value, ok=True, logs=[])


def recordings(directory, pattern, revision):
    digest = hashlib.sha256()
    inputs = {}
    for topic in FILES:
        name = topic + ".test.ts"
        data = (directory / name).read_bytes()
        digest.update(name.encode() + b"\0" + data + b"\0")
        inputs[topic] = data.decode("utf-8")
    if digest.hexdigest() != SHA256:
        raise SystemExit(f"Expected unmodified language tests from {revision}")

    cases = list(vectors(inputs.pop("string-regexp-test262")))
    if len(cases) != 72:
        raise SystemExit("Expected 72 static string and regular expression vectors")
    for topic, text in inputs.items():
        for match in ASSERTION.finditer(text):
            line = text.count("\n", 0, match.start("source")) + 1
            name = f"{topic}:{line}"
            token = match["source"]
            if token.startswith("`") and "${" in token:
                continue
            try:
                source = json.loads(token) if token.startswith('"') else token[1:-1]
                result = expected(text, match.end())
            except ValueError:
                continue
            cases.append(dict(name=name, source=source, value=result, ok=True, logs=[]))

    if len(cases) != 266 or len({case["name"] for case in cases}) != len(cases):
        raise SystemExit("Expected 266 distinct static language tests")
    return [case for case in cases if pattern in case["name"]]
