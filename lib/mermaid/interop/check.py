"""Compare our *public* renderer to valid Mermaid inputs and annotated graphs.

No diagrams are evaluated by a browser or sent to a web service. Checksum
the pinned examples, ask the upstream parser which examples are valid, and
send only those cases to the Rattle inspection program.
"""

from __future__ import annotations

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
from random import Random
import re
import subprocess
import sys
import tarfile
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
REVISION = "13d747ff239f31baa2236df0cd7bdcd158704d9c"
BASE = f"https://raw.githubusercontent.com/mermaid-js/mermaid/{REVISION}/packages/conformance/corpus"
SGR = re.compile(r"\x1b\[[0-9;]*m")
UNSAFE = re.compile(r"[\x00-\x09\x0b-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u206f]")


def corpus(directory, download):
    manifest = [s.split() for s in (HERE / "corpus.sha256").read_text().splitlines()]

    def read_file(spec):
        digest, name = spec
        path = directory / name
        if download and not path.exists():
            with urlopen(f"{BASE}/{name}", timeout=45) as response:
                data = response.read()
            if sha256(data).hexdigest() != digest:
                raise ValueError(f"Invalid upstream file {name}")
            path.parent.mkdir(exist_ok=True, parents=True)
            path.write_bytes(data)
        data = path.read_bytes()
        if sha256(data).hexdigest() != digest:
            raise ValueError(f"Checksum mismatch in {name}")
        return [
            {"id": f"{path.stem}/{i}", "source": case["source"]}
            for i, case in enumerate(json.loads(data))
            if isinstance(case, dict) and isinstance(case.get("source"), str)
        ]

    with ThreadPoolExecutor(max_workers=4) as pool:
        for cases in pool.map(read_file, manifest):
            yield from cases


def examples(directory, download):
    """The separate end-to-end gallery includes interaction and frontmatter cases."""
    if download and not any(directory.rglob("*.mmd")):
        url = f"https://codeload.github.com/mermaid-js/mermaid/tar.gz/{REVISION}"
        prefix = f"mermaid-{REVISION}/e2e/diagrams/"
        with urlopen(url, timeout=180) as response, tarfile.open(fileobj=response, mode="r|gz") as archive:
            for member in archive:
                if not member.name.startswith(prefix) or not member.name.endswith(".mmd"):
                    continue
                path = directory / member.name[len(prefix):]
                if not member.isfile() or member.size > 2**20 or not path.resolve().is_relative_to(directory.resolve()):
                    raise ValueError("Unexpected entry in Mermaid gallery")
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(archive.extractfile(member).read())
    digest = sha256()
    items = []
    for path in sorted(directory.rglob("*.mmd")):
        name = path.relative_to(directory).as_posix()
        data = path.read_bytes()
        digest.update(name.encode() + b"\0" + sha256(data).digest())
        items.append({"id": name, "source": data.decode("utf-8")})
    if digest.hexdigest() != "0e1163133418aa134c9cb19204ac1d76f574e00a6da61a6c518fb96cef197ac8":
        raise ValueError(f"Missing or changed end-to-end gallery at {directory}")
    return items


def graphs(count):
    """Unique one-cell labels make occlusion observable through public output."""
    rng = Random(62026)
    for index in range(count):
        n = 1 + rng.randrange(16)
        direction = ["TB", "LR", "RL", "BT"][index % 4]
        lines = [f"flowchart {direction}"]
        groups = 0
        for node in range(n):
            if node == 0 and index % 3 == 0:
                lines.append("subgraph group[Ż]")
                groups += 1
            lines.append(f'N{node}["{chr(0x410 + node)}"]')
            if groups and node == n // 2:
                lines.append("end")
        # Repeated endpoint pairs, self loops, cycles, fan-outs and isolated
        # vertices. Labels are distinct even between parallel edges.
        edges = [(i, (i + 1) % n) for i in range(n)] if index % 4 else []
        edges += [(rng.randrange(n), rng.randrange(n)) for _ in range(rng.randrange(n + 1))]
        if index % 3 == 0:
            edges.extend([(0, n - 1)] * 2)
        for edge, (a, b) in enumerate(edges):
            link = ["-->", "==>", "-.->", "---"][rng.randrange(4)]
            lines.append(f"N{a} {link}|{chr(0x531 + edge)}| N{b}")
        yield {"id": f"generated/{index}", "source": "\n".join(lines)}


def encode(lines):
    return "".join(json.dumps(s, ensure_ascii=True) + "\n" for s in lines).encode("ascii")


def accepted(inputs):
    response = subprocess.run(
        ["node", str(HERE / "oracle.mjs")],
        input=encode(inputs), stdout=subprocess.PIPE, timeout=180, check=True,
    )
    data = [json.loads(line) for line in response.stdout.split(b"\n") if line]
    assert len(data) == len(inputs), "reference did not report one result per case"
    errors = [r for r in data if "oracleError" in r]
    assert not errors, errors[:3]
    rows = [r for r in data if not r.get("rejected")]
    assert all(not r.get("rejected") for r in data if r["id"].startswith("generated/"))
    return rows


def issues(row, result, width):
    if "error" in result:
        yield result["error"], result.get("reason")
        return
    plain = result["plain"]
    if not plain.strip():
        yield "blank", ""
    if result["widest"] > width:
        yield "width", result["widest"]
    if UNSAFE.search(plain):
        yield "control character", repr(UNSAFE.search(plain).group())
    if SGR.sub("", result["ansi"]) != plain:
        yield "color drift", ""
    if "nodes" not in row:
        return
    graph = result["graph"]
    # Counts matter. Never coalesce parallel edges or self loops in a set.
    for family, size in [("nodes", 1), ("groups", 1), ("edges", 2)]:
        def keys(model):
            # Mermaid reports a group referenced from an edge in both vertices
            # and subgraphs. Rattle keeps one object per ID, flagged as a group.
            groups = {g[0] for g in model["groups"]}
            return Counter(
                tuple(fields[:size]) for fields in model[family]
                if family != "nodes" or fields[0] not in groups
            )

        left, right = keys(row), keys(graph)
        if left != right:
            yield family, {"missing": list((left - right).elements()), "extra": list((right - left).elements())}
    if row["id"].startswith("generated/"):
        for key, length in [("nodes", 2), ("groups", 2), ("edges", 3)]:
            expected = Counter(tuple(s[:length]) for s in row[key])
            actual = Counter(tuple(s) for s in graph[key])
            if expected != actual:
                yield key + " labels", list((expected - actual).elements())
            for parts in expected:
                if not parts[-1] or parts[-1] not in plain:
                    yield "invisible " + key, parts[-1]


def check(binary, cases, widths, report, sample):
    counts = Counter()
    checked = 0
    for width in widths:
        for start in range(0, len(cases), 64):
            batch = cases[start:start + 64]
            requests = [{"source": r["source"], "width": width, "graph": "nodes" in r} for r in batch]
            outcome = subprocess.run(
                [binary], input=encode(requests), stdout=subprocess.PIPE, timeout=60, check=True
            )
            result = [json.loads(s) for s in outcome.stdout.split(b"\n") if s]
            for row, resp in zip(batch, result, strict=True):
                checked += 1
                for why, detail in issues(row, resp, width):
                    counts[why] += 1
                    failure = {
                        "id": row["id"], "kind": row["kind"], "width": width,
                        "reason": why, "detail": detail,
                    }
                    if counts[why] <= sample:
                        print(json.dumps(failure, ensure_ascii=True), file=sys.stderr)
                    if report:
                        failure.update(source=row["source"], output=resp.get("plain"))
                        print(json.dumps(failure, ensure_ascii=True), file=report)
    print(f"Checked {checked:,} plain and ANSI pairs at {widths}. Discrepancies {dict(counts)}")
    return 1 if counts else 0


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("binary", type=Path)
    cli.add_argument("--corpus", type=Path, default=Path.home()/".cache"/"mermaid"/REVISION)
    cli.add_argument("--download", action="store_true", help="fetch missing upstream JSON files")
    cli.add_argument("--gallery", type=Path, help="include the upstream e2e/diagrams directory")
    cli.add_argument("--graphs", type=int, default=128)
    cli.add_argument("--graphs-only", action="store_true")
    cli.add_argument("--widths", nargs="+", type=int, default=[1, 8, 24, 80, 160])
    cli.add_argument("--family", nargs="+", help="only these diagram types")
    cli.add_argument("--report", type=argparse.FileType("w"))
    cli.add_argument("--sample", type=int, default=2)
    args = cli.parse_args()
    inputs = [] if args.graphs_only else list(corpus(args.corpus, args.download))
    if args.gallery:
        inputs.extend(examples(args.gallery, args.download))
    inputs.extend(graphs(args.graphs))
    cases = accepted(inputs)
    print(f"Mermaid accepted {len(cases):,} of {len(inputs):,} fixtures.", flush=True)
    if args.family:
        cases = [case for case in cases if case["kind"] in args.family]
    if not cases:
        cli.error("no accepted inputs selected")
    return check(args.binary.resolve(), cases, args.widths, args.report, args.sample)


if __name__ == "__main__":
    sys.exit(main())
