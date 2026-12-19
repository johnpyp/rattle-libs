"""Run native PsychoScript against recorded JavaScript and TypeScript results, errors and logs."""

import argparse
import json
from pathlib import Path
import subprocess
import sys

import sums


def difference(want, got, path):
    if type(want) in (float, int) and type(got) in (float, int):
        if float(want) == float(got):
            return None
    elif type(want) is type(got):
        if isinstance(want, dict):
            if want.keys() != got.keys():
                return f"{path} keys {sorted(want)} vs {sorted(got)}"
            for key in want:
                if mismatch := difference(want[key], got[key], f"{path}.{key}"):
                    return mismatch
            return None
        if isinstance(want, list):
            for i, (a, b) in enumerate(zip(want, got)):
                if mismatch := difference(a, b, f"{path}[{i}]"):
                    return mismatch
            if len(want) != len(got):
                return f"{path} length {len(want)} vs {len(got)}"
            return None
        if want == got:
            return None
    return f"{path} expected {ascii(want)[:150]}, got {ascii(got)[:150]}"


def compare(case, result):
    if case["ok"] != result["ok"]:
        return f"expected {case.get('kind', 'success')}, got {result.get('kind', 'success')}"
    if "diagnostic" in case:
        if mismatch := difference(case["diagnostic"], result.get("message"), "diagnostic"):
            return mismatch
    field = "value" if case["ok"] else "kind"
    for name in (field, "logs"):
        if mismatch := difference(case[name], result[name], name):
            return mismatch
    return None


def suite(binary, cases, checkpoint, check):
    failures = 0
    outputs = []
    index = 0
    while index < len(cases):
        inputs = (
            {
                "source": case["source"],
                "bindings": case.get("bindings", {}),
                "checkpoint": checkpoint,
                "translate": case.get("translate", {}),
                "typescript": case.get("typescript"),
            }
            for case in cases[index:]
        )
        data = "".join(json.dumps(item) + "\n" for item in inputs)
        proc = subprocess.run(
            [binary], input=data, stdout=subprocess.PIPE, text=True, timeout=180
        )
        for line in proc.stdout.split("\n")[:-1]:
            case = cases[index]
            actual = json.loads(line)
            outputs.append(actual)
            if mismatch := check(case, actual):
                details = actual.get("message", "")
                print(f"FAIL {case['name']} {mismatch} {details[:180]}", flush=True)
                failures += 1
            index += 1
        if proc.returncode == 0:
            if index != len(cases):
                raise SystemExit(f"Missing response for {cases[index]['name']}")
        elif index < len(cases):
            outputs.append(None)
            print(f"FAIL {cases[index]['name']} process exited {proc.returncode}", flush=True)
            failures += 1
            index += 1
        else:
            proc.check_returncode()
    mode = "checkpoint" if checkpoint else "direct"
    print(f"{mode} {len(cases) - failures}/{len(cases)} matched", flush=True)
    return failures, outputs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary", type=Path)
    parser.add_argument("fixtures", type=Path)
    parser.add_argument("--mode", choices=["direct", "checkpoint", "both"], default="both")
    parser.add_argument("--sum-oracle", action="store_true")
    args = parser.parse_args()
    check = sums.compare if args.sum_oracle else compare
    cases = json.loads(args.fixtures.read_text())
    if not cases:
        raise SystemExit("No matching fixtures")
    failures = 0
    if args.mode != "checkpoint":
        count, direct = suite(args.binary, cases, False, check)
        failures += count
    if args.mode != "direct":
        count, resumed = suite(args.binary, cases, True, check)
        failures += count
    if args.mode == "both":
        identical = 0
        for case, first, second in zip(cases, direct, resumed, strict=True):
            if first is None or second is None:
                continue
            if mismatch := difference(first, second, "response"):
                print(f"DIVERGED {case['name']} {mismatch}")
                failures += 1
            else:
                identical += 1
        print(f"direct vs checkpoint {identical}/{len(cases)} identical")
    return bool(failures)


if __name__ == "__main__":
    sys.exit(main())
