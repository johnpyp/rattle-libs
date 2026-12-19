"""Compare the public Rattle example with Tokei 15 on identical source trees."""

import argparse
from collections import Counter
from hashlib import sha256
import json
import os
from pathlib import Path
import random
import shutil
import subprocess
import tempfile

CATALOG = "596748f92a5dca4065cc73e9379cf45615f1c06ba0b5b279b5851edd8258bd05"


def delimiters(literal):
    return literal.replace(r"\"", '"').replace("\\\\", "\\")


def sample(language):
    lines = ["one", "", "    ", "two"]
    for comment in language.get("line_comment", []):
        prefix = delimiters(comment)
        lines.extend([prefix + " first", "   " + prefix + " next", "code " + prefix + " last"])
    for key in ("multi_line_comments", "nested_comments"):
        for pair in language.get(key, []):
            begin, end = map(delimiters, pair)
            lines.extend(
                [
                    begin + " whole " + end,
                    "code " + begin + " start",
                    "",
                    begin + " nest",
                    end + " inner",
                    "outer",
                    end,
                    "code",
                ]
            )
    for key in ("quotes", "verbatim_quotes", "doc_quotes"):
        for pair in language.get(key, []):
            begin, end = map(delimiters, pair)
            lines.extend([begin + " inline " + end, begin + " open", "// # /*", "", end, "code"])
    return "\n".join(lines) + "\n"


def random_sample(language, rng):
    tokens = [
        "",
        " ",
        "x",
        "xx",
        "\t",
        "++",
        "'",
        "\\",
        "\\\\",
        '"',
        "/",
        "//",
        "/*",
        "*/",
        "λ",
        "--",
        "\r",
    ]
    tokens.extend(map(delimiters, language.get("line_comment", [])))
    for key in (
        "quotes",
        "verbatim_quotes",
        "doc_quotes",
        "multi_line_comments",
        "nested_comments",
    ):
        for pair in language.get(key, []):
            tokens.extend(map(delimiters, pair))
    return "\n".join("".join(rng.choices(tokens, k=rng.randrange(11))) for _ in range(250))


def synthesize(root, languages):
    rng = random.Random(500)
    for variant, language in languages.items():
        directory = root / variant
        directory.mkdir()
        body = sample(language)
        random_body = random_sample(language, rng)
        for ext in language.get("extensions", []):
            (directory / ("case." + ext)).write_text(body)
            (directory / ("stress." + ext)).write_text(random_body)
        for name in language.get("filenames", []):
            (directory / name).write_text(body)
        for suffix in language.get("path_suffixes", []):
            (directory / ("case" + suffix)).write_text(body)
        lines = language.get("shebangs", []) + [
            "#!/usr/bin/env " + name for name in language.get("env", [])
        ]
        for i, shebang in enumerate(lines):
            (directory / f"script{i}").write_text(shebang + "\n" + body)


def normalize(value):
    if isinstance(value, dict):
        return {key: normalize(item) for key, item in value.items()}
    if isinstance(value, list):
        return sorted((normalize(item) for item in value), key=lambda report: report["name"])
    return value


def reports(result):
    return {
        record["name"]: (kind, record["stats"])
        for kind, group in result.items()
        for record in group["reports"]
    }


def compare(actual, expected):
    if actual == expected:
        return
    files, wanted = reports(actual), reports(expected)
    failed = [
        path for path in sorted(files.keys() | wanted.keys()) if files.get(path) != wanted.get(path)
    ]
    for path in failed[:25]:
        print(path, "\n  Rattle", files.get(path), "\n  Tokei ", wanted.get(path))
    keys = Counter(path.split("/")[1] for path in failed)
    groups = sorted(k for k in actual.keys() | expected.keys() if actual.get(k) != expected.get(k))
    raise AssertionError(f"{len(failed)} report mismatches {keys}. Changed groups {groups}")


def run(root, *args):
    env = dict(os.environ, HOME=str(root), XDG_CONFIG_HOME=str(root), RAYON_NUM_THREADS="2")
    return subprocess.check_output(args, cwd=root, env=env, text=True, timeout=60)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("count", type=Path, help="built lib/tokei/examples:count")
    parser.add_argument("oracle", type=Path, help="Tokei 15.0.0 compiled with JSON support")
    parser.add_argument("upstream", type=Path, help="checkout at Tokei v15.0.0")
    args = parser.parse_args()
    source = (args.upstream / "languages.json").read_bytes()
    if sha256(source).hexdigest() != CATALOG:
        parser.error("unexpected Tokei language catalog")
    count, oracle = args.count.resolve(), args.oracle.resolve()
    with tempfile.TemporaryDirectory() as work:
        root = Path(work)
        version = run(root, oracle, "--version").strip()
        if not version.startswith("tokei 15.0.0 "):
            parser.error(f"unexpected reference version {version}")
        print(version)
        corpus = root / "corpus"
        corpus.mkdir()
        for category in ("data", "embedding"):
            shutil.copytree(args.upstream / "tests" / category, corpus / category)
        languages = json.loads(source)["languages"]
        synthesize(corpus, languages)
        # Some languages share an extension or require a multipart extension.
        # Explicit tags let both counters dispatch every language by name.
        named = {info.get("name", key) for key, info in languages.items()}
        tags = [f'<style lang="{name}">\nx\n</style>\n' for name in sorted(named)]
        (corpus / "named.html").write_text("".join(tags))
        for docs in ("false", "true"):
            (root / "tokei.toml").write_text(f"treat_doc_strings_as_comments = {docs}\n")
            actual = normalize(json.loads(run(root, count, "corpus")))
            expected = normalize(json.loads(run(root, oracle, "--output", "json", "corpus")))
            print(
                f"doc strings {docs}, {len(expected) - 1} languages, {len(reports(expected))} reports"
            )
            covered = set(reports(expected)["corpus/named.html"][1]["blobs"]) | set(expected)
            assert not named - covered, named - covered
            print(f"{len(named)} catalog languages verified by file or explicit tag")
            compare(actual, expected)


if __name__ == "__main__":
    main()
