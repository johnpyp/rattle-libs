"""Check a pinned PsychoScript JavaScript or TypeScript corpus in an isolated Bazel test."""

import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

REVISION = "e51492a4010f5341ea0786803a53aeaa5a9eec96"
SHA256 = "19c18da1b0d9b408e6712f1926f308fda0f2dbd7a919243cdaa4da9eca9590ac"
TYPESCRIPT_SHA256 = "3bd512b56cea314fd17bdac74dbb33a78038326b94ebd3d56bf521878c15d215"
PACKAGE = "lib/psychoscript/corpus"


def recordings(directory, pattern):
    digest = hashlib.sha256()
    inputs = {}
    for path in sorted(directory.iterdir()):
        if path.suffix not in {".js", ".json"}:
            continue
        data = path.read_bytes()
        digest.update(path.name.encode() + b"\0" + data + b"\0")
        inputs[path.name] = data.decode("utf-8")
    if digest.hexdigest() != SHA256:
        raise SystemExit(f"Expected unmodified conformance/cases from {REVISION}")
    for name, source in inputs.items():
        if not name.endswith(".js") or pattern not in name:
            continue
        stem = name[:-3]
        expected = json.loads(inputs[stem + ".json"])
        if expected.get("metadata") is not None:
            raise SystemExit(f"{stem} requires unsupported metadata")
        yield dict(name=stem, source=source, **expected)


def typescript_recordings(path, pattern):
    # The upstream TypeScript test embeds a JSON table. Read the data
    # directly, without executing the test module or loading its runtime.
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != TYPESCRIPT_SHA256:
        raise SystemExit(f"Expected unmodified test/typescript.test.ts from {REVISION}")
    marker = "const PARITY_CASES: ReadonlyArray<ParityCase> = "
    table = data.decode("utf-8").split(marker, 1)[1]
    rows, _ = json.JSONDecoder().raw_decode(table)
    for row in rows:
        if pattern not in row["name"]:
            continue
        expected = row["execute"]
        compiled = row["compile"]
        if compiled["ok"] != expected["ok"] or compiled.get("error") != expected.get("error"):
            raise SystemExit(f"{row['name']} has different compile and execution expectations")
        case = {
            "name": row["name"],
            "source": row["code"],
            "typescript": row["typescript"],
            "ok": expected["ok"],
            "logs": expected["logs"],
        }
        if expected["ok"]:
            case["value"] = expected["value"]
        else:
            error = expected["error"]
            line, column = error["location"]
            case["kind"] = error["kind"]
            # Match the message and UTF-16 location in Diagnostic's display
            # format. The TypeScript host appends its own source excerpt.
            case["diagnostic"] = f"{line}:{column}: {error['message'].splitlines()[0]}"
        yield case


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path, help=f"anomalyco/psychoscript at {REVISION}")
    suite = parser.add_mutually_exclusive_group()
    suite.add_argument("--typescript", action="store_true", help="run the TypeScript parity table")
    suite.add_argument("--language", action="store_true", help="run static JavaScript assertions from test/")
    suite.add_argument(
        "--sum-oracle", action="store_true", help="check the recorded sums against exact arithmetic"
    )
    parser.add_argument("--filter", default="", help="case name substring")
    parser.add_argument("--mode", choices=["direct", "checkpoint", "both"], default="both")
    args = parser.parse_args()
    if args.sum_oracle:
        from sums import instrument

        if args.filter:
            parser.error("--sum-oracle selects only std-sum-precise")
        (case,) = recordings(args.checkout / "rust/conformance/cases", "std-sum-precise")
        cases = [instrument(case)]
    elif args.language:
        from language import recordings as language_recordings

        cases = language_recordings(args.checkout / "test", args.filter, REVISION)
    elif args.typescript:
        cases = list(typescript_recordings(args.checkout / "test/typescript.test.ts", args.filter))
    else:
        cases = list(recordings(args.checkout / "rust/conformance/cases", args.filter))
    if not cases:
        raise SystemExit("No matching fixtures")
    corpus = Path(__file__).resolve().parent
    with tempfile.TemporaryDirectory(prefix="psychoscript-") as temp:
        overlay = Path(temp) / PACKAGE
        overlay.mkdir(parents=True)
        for file in ["BUILD.bazel", "compare.py", "sums.py"]:
            shutil.copyfile(corpus / file, overlay / file)
        shutil.copytree(corpus / "src", overlay / "src")
        (overlay / "suite.json").write_text(json.dumps(cases))
        return subprocess.call(
            [
                "bazelisk", "test", f"--package_path={temp}:%workspace%",
                f"//{PACKAGE}:compare", "--nocache_test_results", "--test_output=all",
                f"--test_arg=--mode={args.mode}",
                *(["--test_arg=--sum-oracle"] if args.sum_oracle else []),
            ],
            cwd=corpus.parents[2],
        )


if __name__ == "__main__":
    sys.exit(main())
