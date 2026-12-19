"""Exercise the Rattle executable in a disposable filesystem, with no reference rg."""

import gzip
import json
import os
from pathlib import Path
import select
import subprocess
import sys
import tempfile
import tty


class Commands:
    def __init__(self, binary, work):
        self.executable = Path(binary).resolve()
        self.work = work
        self.environment = {"PATH": "/usr/bin:/bin", "HOME": str(work), "LC_ALL": "C.UTF-8"}

    def run(self, *args, data=None, status=0, env=None, diagnostics=False):
        result = subprocess.run(
            [self.executable, *args],
            cwd=self.work, env=self.environment | (env or {}),
            input=data, stdin=subprocess.DEVNULL if data is None else None,
            capture_output=True, timeout=10,
        )
        assert result.returncode == status, (args, result)
        if isinstance(diagnostics, bytes):
            assert diagnostics in result.stderr, (args, result.stderr)
        else:
            assert bool(result.stderr) == diagnostics, (args, result.stderr)
        return result.stdout

    def commands(self):
        assert self.run("-V") == b"ripgrep 16.0.0 (Rattle)\n"
        assert b"bounded (-P)" in self.run("--version")
        for mode in ("-h", "--help"):
            help_text = self.run(mode)
            for option in (b"--engine", b"-P, --bounded", b"--regex-work-limit"):
                assert option in help_text
        self.run("--engine=other", "foo", status=2, diagnostics=b"default, bounded or auto")
        for artifact in ("man", "complete-bash", "complete-zsh", "complete-fish",
                         "complete-nushell", "complete-powershell"):
            text = self.run("--generate", artifact)
            assert len(text) > 400 and b"bounded" in text, artifact
            assert b"regex-work-limit" in text.replace(b"\\-", b"-"), artifact
        assert b"rust: *.rs" in self.run("--type-list")
        self.run("--no-such-flag", status=2, diagnostics=True)
        self.run("(", "-", data=b"", status=2, diagnostics=True)
        self.run("-e", ")(", "-", data=b"text\n", status=2, diagnostics=b"unopened group")
        self.run("absent", "-", data=b"present", status=1)
        self.run("--no-messages", "absent", "missing", status=2)
        self.run("abc", "-", "-", status=2, diagnostics=b"stdin has already been consumed")
        self.run("--in", "-", "abc", data=b"file\0", status=2, diagnostics=b"use --in0")
        self.run("-f-", "-", data=b"file\n", status=2, diagnostics=b"while also searching stdin")
        self.run("-f-", data=b"valid\nfo\xff\n", status=2,
                 diagnostics=b"<stdin>:2: found invalid UTF-8 in pattern at byte offset 2: fo\\xFF")

    def search(self):
        raw = "π café café\n".encode()
        expected = "1:4:3:café\n1:10:9:café\n".encode()
        assert self.run("-nob", "--column", "(?P<word>café)", data=raw) == expected
        assert self.run("-P", "-or", "<$1>", r"(?<=call\()([a-z]+)\)",
                        data=b"call(example)\n") == b"<example>\n"
        assert self.run("--engine=auto", "-o", r"(?<=prefix:)foo",
                        data=b"prefix:foo\n") == b"foo\n"
        assert self.run("-Uor", "$first:$last", r"(?P<first>one)\n(?P<last>two)",
                        data=b"one\ntwo\n") == b"one:two\n"
        # A zero-width prefix can consume two start positions on one
        # selected line. Without a limit the matcher keeps all preceding
        # context while computing the next capture (upstream issue 3180).
        assert self.run("-U", "-m2", "^", data=b"one\ntwo\nthree\n") == b"one\n"
        adjacent = r"(^|[^a-z])((([a-z]+)?)\s)?b(\s([a-z]+)?)($|[^a-z])"
        for engine in ("default", "bounded"):
            assert self.run("--engine", engine, "-U", "-rx", adjacent,
                            data=b" b b b b b b b b\nc\n") == b"xbxbx\n"
        assert self.run("--null-data", "-no", "^a.*$",
                        data=b"a\nb\0alpha\0beta\0") == b"2:alpha\0"
        assert self.run("-n", "-C1", "--context-separator", "gap", "foo",
                        data=b"a\nfoo\nb\nc\nd\nfoo\ne\n") == b"1-a\n2:foo\n3-b\ngap\n5-d\n6:foo\n7-e\n"
        assert self.run("fox", data="fox\n".encode("utf-16")) == b"fox\n"
        assert self.run("--max-bytes=6", "fo", data="fox\n".encode("utf-16")) == b"fo\n"
        assert self.run("-Ewindows-1252", "café", data=b"caf\xe9\n") == "café\n".encode()
        assert self.run("--crlf", "-nx", "fox", data=b"fox\r\nbad\r\n") == b"1:fox\r\n"
        assert self.run("--max-bytes=3", "cat", data=b"catdog") == b"cat\n"
        assert self.run("-o", "-e", "(?i)foo", "-e", "bar", data=b"FOO BAR\n") == b"FOO\n"
        assert self.run("-ow", "-e", "-2", data=b"x-2 -2\n") == b"-2\n"
        assert self.run("--stats", "--quiet", "x", data=b"x x\n").startswith(b"\n2 matches\n1 matched lines\n")
        assert b"\x1b[" in self.run("--color=always", "x", data=b"x\n")

    def bounded(self):
        echoed = r"(?<=id=)(?<word>\w+)-\k<word>(?!\w)"
        data = "id=été-été id=yes-no id=fox-foxy\n".encode()
        for choice in ("-P", "--bounded", "--engine=bounded", "--engine=auto"):
            assert self.run(choice, "-or", "[$word]", echoed, data=data) == "[été]\n".encode()
        assert self.run("-P", "-o", r"(?<![a-z])([a-z]+) \1", data=b"ha ha!\n") == b"ha ha\n"
        assert self.run("-P", "-Uor", "$1", r"(?<=tag:)(\w+)\n\1",
                        data=b"tag:ok\nok\n") == b"ok\n"
        assert self.run("-P", "-or", "$1/$2", r"(?<=(foo)):(?=(bar))",
                        data=b"foo:bar\n") == b"foo/bar\n"
        assert self.run("-P", "-x", "--crlf", r"(go) \1", data=b"go go\r\n") == b"go go\r\n"
        assert self.run("-P", "-S", "-o", r"(?<=prefix:)foo",
                        data=b"PREFIX:FOO\n") == b"FOO\n"
        assert self.run("-P", "-o", "-F", r"(\w+)\1", data=b"(\\w+)\\1\n") == b"(\\w+)\\1\n"
        assert self.run("-P", "--no-unicode", "-o", r"(\xFF)\1",
                        data=b"x\xff\xff\n") == b"\xff\xff\n"
        for flags in (["-P", "--no-bounded"], ["-P", "--engine=default"]):
            self.run(*flags, echoed, data=data, status=2, diagnostics=b"--engine auto")
        self.run("-P", "(?R)", data=data, status=2, diagnostics=b"bounded regex")
        for choice in ("-P", "--engine=auto", "--engine=default"):
            for expressions in [("-w", ")("), ("-x", ")("), ("-e", "foo", "-e", ")(")]:
                self.run(choice, *expressions, data=data, status=2, diagnostics=b"unopened group")
        # Lone LF and CRLF both end a record, neither creates an extra one.
        blank = self.run("-P", "--crlf", "-nx", "", data=b"abc\n\r\ndef\r\n\n")
        assert blank == b"2:\r\n4:\n", blank
        for choice in ("-P", "--engine=auto", "--engine=default"):
            self.run(choice, "-e", "[a", "-e", "b]", data=data, status=2, diagnostics=True)
            assert self.run(choice, "-x", "-e", "(?x)foo # rest", "-e", "bar",
                            data=b"foo\nFOO\nbar\n") == b"foo\nbar\n"
        self.run("--engine=auto", r"a\nb", data=data, status=2, diagnostics=b"--multiline")
        self.run("--engine=auto", r"\x00", data=data, status=2, diagnostics=b"--text")
        # Automatic selection only retries compilation. Exhaustion is an
        # error, and an ordinary expression remains on the linear engine.
        for choice in ("-P", "--engine=auto"):
            self.run(choice, "--regex-work-limit=1", "a(?=b)", data=b"aaab\n",
                     status=2, diagnostics=b"work limit")
            self.run(choice, "--regex-size-limit=1", "a.+", data=b"abc\n",
                     status=2, diagnostics=b"compiled regex exceeds")
            self.run(choice, "(?1)", data=data, status=2, diagnostics=b"bounded regex")
        assert self.run("--engine=auto", "--regex-work-limit=1", "ab",
                        data=b"aaab\n") == b"aaab\n"

    def records(self):
        raw = self.run("--json", "-r", "<$1>", "(foo)", data=b"foo\xff\n")
        records = [json.loads(line) for line in raw.splitlines()]
        assert [record["type"] for record in records] == ["begin", "match", "end", "summary"]
        assert records[0]["data"]["path"] == {"text": "<stdin>"}
        assert records[1]["data"]["lines"] == {"bytes": "Zm9v/wo="}
        assert records[1]["data"]["submatches"] == [
            {"match": {"text": "foo"}, "replacement": {"text": "<foo>"}, "start": 0, "end": 3}
        ]
        report = records[-1]["data"]["stats"]
        assert (report["matches"], report["bytes_searched"]) == (1, 5)
        assert report["bytes_printed"] == sum(map(len, raw.splitlines(keepends=True)[:2]))

    def streams(self):
        # The producer has more to say. A consumer with a complete line
        # must make progress without waiting for the producer's EOF.
        for option in ("--line-buffered", "--quiet"):
            child = subprocess.Popen(
                [self.executable, option, "needle", "-"],
                cwd=self.work, env=self.environment,
                stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            )
            try:
                child.stdin.write(b"needle\n")
                child.stdin.flush()
                if option == "--line-buffered":
                    assert select.select([child.stdout], [], [], 5)[0], "buffered until EOF"
                    assert child.stdout.readline() == b"needle\n"
                    child.stdin.close()
                assert child.wait(timeout=5) == 0
                assert not child.stderr.read()
            finally:
                if child.poll() is None:
                    child.kill()
                    child.wait()
                child.stdin.close()
                child.stdout.close()
                child.stderr.close()

        # With the downstream reader gone, stop even when the producer
        # has more than a full output buffer to offer.
        rx, tx = os.pipe()
        os.close(rx)
        try:
            result = subprocess.run(
                [self.executable, "foo", "-"], input=b"foo\n" * 65536,
                stdout=tx, stderr=subprocess.PIPE, timeout=5, cwd=self.work, env=self.environment,
            )
            assert result.returncode == 0 and not result.stderr, result
        finally:
            os.close(tx)

    def terminal(self):
        # Read from a raw pseudo-terminal to exercise the isatty
        # path without shell startup files or CRLF translation.
        directory = self.work / "tty"
        directory.mkdir()
        for name in ("a", "b\x1b[1m"):
            (directory / name).write_bytes(b"foo\0")
        rx, tx = os.openpty()
        try:
            tty.setraw(tx)
            result = subprocess.run(
                [self.executable, "--sort=path", "--null-data", "foo", "tty"],
                stdin=subprocess.DEVNULL, stdout=tx, stderr=subprocess.PIPE, timeout=5,
                cwd=self.work, env=self.environment | {"TERM": "xterm", "NO_COLOR": "1"},
            )
            assert result.returncode == 0 and not result.stderr, result
            expected = "\0".join(["tty/a", "1:foo", "", "tty/b\ufffd[1m", "1:foo", ""]).encode()
            received = b""
            while len(received) < len(expected):
                assert select.select([rx], [], [], 5)[0]
                received += os.read(rx, 2048)
            assert received == expected
        finally:
            os.close(rx)
            os.close(tx)

    def paths(self):
        tree = self.work / "notes"
        tree.mkdir()
        (tree / ".git").mkdir()
        (tree / ".gitignore").write_text("draft\n")
        (tree / ".rgignore").write_text("private\n")
        for name in ("a.txt", "b.txt", ".hidden", "private", "draft"):
            (tree / name).write_bytes(b"first\nexample\n")
        assert self.run("--debug", "--files", "--sort=path", "notes", diagnostics=b".rgignore") == (
            b"notes/a.txt\nnotes/b.txt\n"
        )
        assert self.run("--files", "--sort=path", "notes") == b"notes/a.txt\nnotes/b.txt\n"
        assert self.run("--files", "--sortr=path", "-g", "*.txt", "-0", "notes") == b"notes/b.txt\0notes/a.txt\0"
        assert self.run("--type-add=notes:*.txt", "-tnotes", "--sort=path", "-cl", "example",
                        "notes") == b"notes/a.txt\nnotes/b.txt\n"
        expected = b"notes/a.txt\n2:example\n\nnotes/b.txt\n2:example\n"
        for mechanism in ("--mmap", "--no-mmap"):
            assert self.run(mechanism, "--heading", "-n", "--sort=path", "example", "notes") == expected
        listing = self.work / "inputs"
        listing.write_bytes(b"notes/b.txt\0notes/a.txt")
        assert self.run("-j1", "-l", "example", "--in0", "inputs") == b"notes/b.txt\nnotes/a.txt\n"
        (self.work / "patterns").write_bytes(b"example\r\nsecond")
        assert self.run("-fpatterns", "notes/a.txt") == b"example\n"
        redirected = tree / "out"
        with redirected.open("wb") as target:
            result = subprocess.run(
                [self.executable, "--sort=path", "example", "notes"],
                stdout=target, stderr=subprocess.PIPE, timeout=5, cwd=self.work, env=self.environment,
            )
        assert result.returncode == 0 and not result.stderr
        assert redirected.read_bytes() == b"notes/a.txt:example\nnotes/b.txt:example\n"
        # Check arbitrary OS path bytes and path serialization.
        name = os.fsdecode(b"name-\xff")
        (self.work / name).write_bytes(b"example\n")
        assert self.run("-l0", "example", name) == b"name-\xff\0"
        assert json.loads(self.run("--json", "example", name).splitlines()[0])["data"]["path"] == {
            "bytes": "bmFtZS3/"
        }

    def parallel(self):
        root = self.work / "parallel"
        root.mkdir()
        files = [f"f{i:03}" for i in range(64)]
        for name in files:
            (root / name).write_text(("target " + name + "\n") * 8)
        paths = self.run("--files", "-0", "-j4", "parallel")
        assert sorted(paths.rstrip(b"\0").split(b"\0")) == [f"parallel/{name}".encode() for name in files]
        output = self.run("-j4", "-n", "target", "parallel")
        rows = output.splitlines()
        assert len(rows) == 8 * len(files)
        groups = [rows[i:i + 8] for i in range(0, len(rows), 8)]
        for name, group in zip(files, sorted(groups)):
            expected = [f"parallel/{name}:{i}:target {name}".encode() for i in range(1, 9)]
            assert expected == group, group
        assert self.run("-qj4", "target", "parallel") == b""
        self.run("-j4", "absent", "parallel", status=1)

    def filters(self):
        report = self.work / os.fsdecode(b"report with spaces-\xff")
        report.write_bytes(b"contents\n")
        executable = self.work / "prepare"
        executable.write_text(
            '#!/bin/sh\n'
            'test -f "$1" && test -f /dev/stdin || exit 17\n'
            'read -r line\n'
            'printf "%s %s\\n" "$TAG" "$line"\n'
        )
        executable.chmod(0o700)
        assert self.run("--pre", "./prepare", "tag", report.name,
                        env={"TAG": "tag"}) == b"tag contents\n"
        assert self.run("--pre", "./prepare", "--pre-glob=*.csv", "contents", report.name) == b"contents\n"
        self.run("--pre", "./missing", "contents", report.name, status=2,
                 diagnostics=b"preprocessor command could not start")
        self.run("--pre", "false", "contents", report.name, status=2,
                 diagnostics=b"<stderr is empty>")
        # Exceed both pipe capacities. The helper must drain stderr while
        # searching and terminate the remaining output after a quiet match.
        executable.write_text(
            '#!/bin/sh\n'
            'head -c 131072 /dev/zero >&2\n'
            'printf "ready\\n"\n'
            'head -c 524288 /dev/zero\n'
        )
        assert self.run("--pre", "./prepare", "-qa", "ready", report.name) == b""
        assert self.run("-z", "contents", report.name) == b"contents\n"
        if Path("/usr/bin/gzip").exists():
            for name in ("compressed.gz", "no-extension"):
                (self.work / name).write_bytes(gzip.compress(b"compressed\n"))
                assert self.run("-z", "compressed", name) == b"compressed\n"

    def config(self):
        config = self.work / "options"
        config.write_text("# options\n--ignore-case\n--line-number\n")
        env = {"RIPGREP_CONFIG_PATH": str(config)}
        assert self.run("foo", data=b"FOO\n", env=env) == b"1:FOO\n"
        self.run("--no-config", "foo", data=b"FOO\n", env=env, status=1)
        invalid = {"RIPGREP_THREADS": "two"}
        self.run("--type-list", env=invalid, status=2, diagnostics=b"invalid digit found in string")
        assert self.run("-j1", "foo", data=b"foo\n", env=invalid) == b"foo\n"
        self.run("--files", "options", "missing", env={"RIPGREP_THREADS": "1"},
                 status=2, diagnostics=b"IO error for operation on missing")
        self.run("--case-sensitive", "foo", data=b"FOO\n", env=env, status=1)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="rg-command-") as path:
        tests = Commands(sys.argv[1], Path(path))
        tests.commands()
        tests.search()
        tests.bounded()
        tests.records()
        tests.streams()
        tests.terminal()
        tests.paths()
        tests.parallel()
        tests.filters()
        tests.config()
