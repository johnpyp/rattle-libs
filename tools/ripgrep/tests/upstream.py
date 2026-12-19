"""Run the pinned, unmodified ripgrep integration suite against an explicit binary."""

import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

RELEASE = "16.0.0"
COMMIT = "669cb4c755db20b26c3af3d923c042ae224c7496"
CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache"))
DEFAULT = CACHE / "rattle-libs" / "ripgrep-16"


def checkout(path):
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["git", "clone", "--depth=1", "--branch", RELEASE,
                        "https://github.com/BurntSushi/ripgrep.git", path], check=True)
    git = ["git", "-C", path]
    revision = subprocess.check_output([*git, "rev-parse", "HEAD"], text=True).strip()
    if revision != COMMIT or subprocess.run([*git, "diff", "--quiet", "HEAD", "--"]).returncode:
        raise SystemExit(f"Expected an unmodified ripgrep checkout at {COMMIT}. Use --source PATH.")
    return path


def build(source, pcre2):
    command = ["cargo", "test", "--locked", "--test", "integration", "--no-run",
               "--message-format=json-render-diagnostics"]
    if pcre2:
        command.extend(["--features", "pcre2"])
    build = subprocess.run(command, cwd=source, stdout=subprocess.PIPE, text=True, check=True)
    tests = [record["executable"] for line in build.stdout.splitlines()
             if (record := json.loads(line)).get("executable")
             and record["target"]["name"] == "integration"]
    if len(tests) != 1:
        raise SystemExit("Cargo did not produce the pinned integration test harness.")
    return tests[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("executable", type=Path, help="path to the rg binary under test")
    parser.add_argument("filters", nargs="*", help="optional Rust test name filters")
    parser.add_argument("--source", type=Path, default=DEFAULT)
    parser.add_argument("--native-only", action="store_true",
                        help="omit the upstream pcre2 feature for a separate native run")
    parser.add_argument("--threads", type=int, default=4)
    args = parser.parse_args()
    executable = args.executable.absolute()
    if not executable.is_file() or not os.access(executable, os.X_OK):
        parser.error(f"Build the candidate binary first. Cannot execute {executable}")
    source = checkout(args.source.absolute())
    tests = build(source, not args.native_only)
    print(f"ripgrep {RELEASE} integration tests against {executable}", flush=True)
    with tempfile.TemporaryDirectory(prefix="rg-test-") as temp:
        env = dict(os.environ, CARGO_BIN_EXE_rg=str(executable), TMPDIR=temp)
        for key in ("RIPGREP_CONFIG_PATH", "NO_COLOR", "GREP_COLORS", "RIPGREP_HYPERLINK_FORMAT"):
            env.pop(key, None)
        run = subprocess.run([tests, "--test-threads", str(args.threads), *args.filters],
                             cwd=source, env=env)
    return run.returncode


if __name__ == "__main__":
    raise SystemExit(main())
