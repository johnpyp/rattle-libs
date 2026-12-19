"""Replay only Codex exec cells through an inert local Rattle host.

The probe gets no tool bindings connected to real services. The adapter streams
only program sources, keeps store/load state per rollout and prints counts.
Neither guest output nor diagnostics containing source text reach the report.
"""

import argparse
from collections import Counter
from collections.abc import Iterator
from datetime import datetime
import json
from pathlib import Path
import re
import resource
import subprocess
import sys

TOOL = re.compile(r"\btools\.([a-zA-Z_$][\w$]{0,119})", re.ASCII)
HELPER = re.compile(r"\beval\s*\(\s*load\s*\(")


def instant(value: str) -> datetime:
    cutoff = datetime.fromisoformat(value)
    if cutoff.tzinfo is None:
        raise ValueError("Include a time zone in the cutoff.")
    return cutoff


def cells(path: Path, before: datetime | None = None) -> Iterator[tuple[str, str]]:
    with path.open("rb") as file:
        for raw in file:
            if b'"custom_tool_call"' not in raw or b'"exec"' not in raw:
                continue
            try:
                row = json.loads(raw)
            except (ValueError, UnicodeError):
                continue
            if not isinstance(row, dict) or row.get("type") != "response_item":
                continue
            if before is not None:
                try:
                    timestamp = instant(row["timestamp"])
                except (ValueError, KeyError, TypeError):
                    continue
                if timestamp >= before:
                    continue
            call = row.get("payload")
            if not isinstance(call, dict) or call.get("type") != "custom_tool_call" or call.get("name") != "exec":
                continue
            identifier = call.get("call_id")
            source = call.get("input")
            if isinstance(source, str) and (identifier is None or isinstance(identifier, str)):
                yield identifier or "", source


def measure(probe: Path, paths: list[Path], *, checkpoint: bool, limit: int, before: datetime | None = None) -> dict:
    counts, failures, helpers = Counter(), Counter(), Counter()
    boundaries = Counter()
    seen = set()
    for path in paths:
        names = {"exec_command", "apply_patch", "write_stdin"}
        proc = None
        try:
            for identifier, source in cells(path, before):
                if limit and counts["cells"] >= limit:
                    break
                if proc is None:
                    counts["rollouts"] += 1
                    proc = subprocess.Popen(
                        [str(probe.resolve(strict=True))],
                        env={}, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                        stderr=subprocess.DEVNULL,
                    )
                names.update(TOOL.findall(source))
                request = {"source": source, "names": sorted(names), "checkpoint": checkpoint}
                proc.stdin.write(json.dumps(request, ensure_ascii=False).encode() + b"\n")
                proc.stdin.flush()
                line = proc.stdout.readline()
                if not line:
                    raise RuntimeError(f"Probe stopped at cell {counts['cells'] + 1}.")
                response = json.loads(line)
                # Forks need the old cell's bindings but it counts only once.
                if identifier and identifier in seen:
                    counts["inherited"] += 1
                    continue
                if identifier:
                    seen.add(identifier)
                counts["cells"] += 1
                for key in ("tools", "loads", "missing", "checkpoints"):
                    counts[key] += response.get(key, 0)
                kind = response.get("diagnostic")
                if kind:
                    failures[kind] += 1
                    # A failure after a stub response cannot establish parity
                    # with a run that observed a real file, command, or model.
                    if response.get("missing"):
                        boundaries["after_missing_load"] += 1
                    elif response.get("tools"):
                        boundaries["after_stub_response"] += 1
                    else:
                        boundaries["before_stub_response"] += 1
                else:
                    counts["completed"] += 1
                if HELPER.search(source):
                    helpers[kind or "completed"] += 1
        finally:
            if proc:
                proc.stdin.close()
                proc.stdout.close()
                if proc.wait(timeout=10):
                    raise RuntimeError("The guest probe failed.")
        if limit and counts["cells"] >= limit:
            break
    return {
        "counts": dict(counts), "failures": dict(failures),
        "failure_context": dict(boundaries), "stored_helpers": dict(helpers),
    }


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("probe", type=Path)
    cli.add_argument("input", type=Path, help="Rollout file or directory of JSONL rollouts")
    cli.add_argument("--checkpoint", action="store_true", help="Restore at every asynchronous batch")
    cli.add_argument("--limit", type=int, default=0, help="Maximum counted cells (zero for all)")
    cli.add_argument("--before", type=instant, help="Only include cells before this ISO 8601 timestamp")
    args = cli.parse_args()
    if args.limit < 0:
        cli.error("--limit must be nonnegative")
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    paths = [args.input] if args.input.is_file() else sorted(args.input.rglob("*.jsonl"))
    if not paths:
        cli.error("No JSONL rollouts found.")
    report = measure(args.probe, paths, checkpoint=args.checkpoint, limit=args.limit, before=args.before)
    print(json.dumps(report, indent=2, sort_keys=True))
    return 0 if report["counts"].get("cells") else 1


if __name__ == "__main__":
    sys.exit(main())
