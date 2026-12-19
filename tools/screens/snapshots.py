"""Pass settled tmux captures from a Bazel worker to an explicit local review."""

from contextlib import ExitStack
import difflib
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import sys
from zipfile import BadZipFile, ZipFile

PREFIX = "rattle-screen-"
MAX_SIZE = 1024 * 1024


def diff(path, expected, actual):
    lines = difflib.unified_diff(
        expected.splitlines(True), actual.splitlines(True), fromfile=str(path), tofile="actual"
    )
    return "".join(lines).replace("\x1b", "\\x1b").replace("\r", "\\r")


def _digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def _snapshot(name):
    parts = name.split("/")
    if (
        "snapshots" not in parts[:-1]
        or not name.endswith(".txt")
        or not all(re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.-]*", part) for part in parts)
    ):
        raise ValueError(f"Expected a relative path to a snapshots/*.txt file, got {name!r}")
    return Path(name)


def _filename(name):
    # One flat output per golden, including when different suites reuse a basename.
    return f"{PREFIX}{_digest(name)}.json"


def capture_target(path, *, update=False):
    if os.environ.get("RATTLE_CAPTURE_SNAPSHOTS") != "1":
        return None
    if update:
        raise ValueError("Choose either snapshot capture or a local update.")
    if "snapshots" not in path.parts:
        return None
    outputs = os.environ.get("TEST_UNDECLARED_OUTPUTS_DIR")
    src = os.environ.get("TEST_SRCDIR")
    workspace = os.environ.get("TEST_WORKSPACE")
    if not outputs or not src or not workspace:
        raise ValueError("Snapshot capture requires a Bazel test with undeclared outputs.")
    if Path(outputs).is_symlink() or not Path(outputs).is_dir():
        raise ValueError("Expected a regular directory for undeclared test outputs.")
    # Preserve the logical runfiles path. Bazel may symlink the input itself.
    name = path.absolute().relative_to(Path(src) / workspace).as_posix()
    _snapshot(name)
    return Path(outputs) / _filename(name), name


def record(target, expected, actual):
    output, name = target
    data = json.dumps(
        {"path": name, "baseline": _digest(expected), "screen": actual}, ensure_ascii=False
    ).encode()
    if len(data) > MAX_SIZE:
        raise ValueError(f"Snapshot exceeds 1 MiB: {name}")
    try:
        with output.open("xb") as file:
            file.write(data)
    except FileExistsError:
        if output.is_symlink() or not output.is_file():
            raise ValueError(f"Unexpected snapshot output for {name}.")
        if output.read_bytes() != data:
            raise AssertionError(f"Different screens captured for {name} on repeated visits.")


def _candidates(archives):
    records = {}
    for path in archives:
        try:
            with ZipFile(path) as archive:
                for item in archive.infolist():
                    if not item.filename.startswith(PREFIX):
                        continue
                    if item.file_size > MAX_SIZE:
                        raise ValueError("Snapshot exceeds 1 MiB.")
                    data = json.loads(archive.read(item))
                    if not isinstance(data, dict) or not all(
                        isinstance(data.get(key), str) for key in ("path", "baseline", "screen")
                    ):
                        raise ValueError("Invalid snapshot record.")
                    name = data["path"]
                    relative = _snapshot(name)
                    if item.filename != _filename(name):
                        raise ValueError(f"Snapshot file name does not match {name}.")
                    record = data["baseline"], data["screen"]
                    if records.setdefault(relative, record) != record:
                        raise ValueError(f"Conflicting captures for {name}.")
        except FileNotFoundError:
            print(f"screen: missing capture archive {path}", file=sys.stderr)
        except BadZipFile as error:
            raise ValueError(f"Invalid capture archive {path}.") from error
    if not records:
        raise ValueError("No captured snapshots found. Check the Bazel test outputs.")
    return records


def _existing(root, path, writable):
    """Open a checkout file in place. Never create a path or follow symlinks."""
    directory = os.O_DIRECTORY | os.O_NOFOLLOW
    parent = os.open(root, directory)
    try:
        for part in path.parts[:-1]:
            child = os.open(part, directory, dir_fd=parent)
            os.close(parent)
            parent = child
        mode = os.O_RDWR if writable else os.O_RDONLY
        fd = os.open(path.name, mode | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=parent)
    finally:
        os.close(parent)
    info = os.fstat(fd)
    if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1:
        os.close(fd)
        raise ValueError(f"Expected a regular snapshot without other links: {path}")
    return os.fdopen(fd, "r+b" if writable else "rb")


def review(archives, *, apply=False):
    """Preview changes, or apply only after checking the whole batch."""
    root = Path(os.environ.get("BUILD_WORKSPACE_DIRECTORY", Path.cwd()))
    records = _candidates(archives)
    with ExitStack() as stack:
        changes = []
        for path, (baseline, actual) in sorted(records.items()):
            file = stack.enter_context(_existing(root, path, apply))
            expected = file.read().decode()
            if expected == actual:
                continue
            if _digest(expected) != baseline:
                raise ValueError(f"Snapshot changed since capture: {path}. Rerun its test.")
            sys.stdout.write(diff(path, expected, actual))
            changes.append((file, actual))
        if apply:
            for file, actual in changes:
                file.seek(0)
                file.write(actual.encode())
                file.truncate()
        verb = "updated" if apply else "changed"
        print(f"{len(records)} snapshots reviewed, {len(changes)} {verb}.")
