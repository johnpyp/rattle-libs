"""Run the native command on small source trees with private config directories."""

import fcntl
import json
import os
from pathlib import Path
import select
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import termios
import tty


class Fixture:
    def __init__(self, program, root, *, classic=False):
        self.prefix = ["--classic"] if classic else []
        self.binary = Path(program).resolve()
        self.cwd = root / "source"
        self.home = root / "home"
        self.config = root / "config"
        for folder in self.cwd, self.home, self.config:
            folder.mkdir(exist_ok=True)
        self.env = {
            "PATH": "/usr/bin:/bin",
            "HOME": str(self.home),
            "XDG_CONFIG_HOME": str(self.config),
            "LANG": "C.UTF-8",
            "RAYON_NUM_THREADS": "1",
        }

    def write(self, name, content):
        path = self.cwd / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def run(self, *args, env=None, data=None, status=0, message=None):
        process = subprocess.run(
            [self.binary, *self.prefix, *args],
            cwd=self.cwd,
            env=self.env | (env or {}),
            input=data,
            stdin=subprocess.DEVNULL if data is None else None,
            capture_output=True,
            text=True,
            timeout=10,
        )
        assert process.returncode == status, (args, process.returncode, process.stderr)
        if message is not None:
            assert message in process.stderr, (args, message, process.stderr)
        elif not status:
            assert not process.stderr, (args, process.stderr)
        else:
            assert process.stderr and not process.stdout, (args, process)
        return process.stdout

    def report(self, *args, **kwargs):
        return json.loads(self.run("-o", "json", *args, **kwargs))


class Checks(Fixture):
    def commands(self):
        assert (
            self.run("-V") == "tokei 15.0.0 compiled with serialization support: json, cbor, yaml\n"
        )
        help_text = self.run("--help")
        for (
            flag
        ) in "classic columns exclude files input hidden languages no-ignore no-ignore-parent no-ignore-dot no-ignore-vcs output streaming sort rsort types compact num-format verbose completions man".split():
            assert "--" + flag in help_text, flag
        page = self.run("--man")
        assert page.startswith('.TH "TOKEI" "1"')
        assert r"\-\-streaming" in page and ".SH EXAMPLES" in page and "Rattle" in page
        for shell in "bash", "fish", "zsh":
            script = self.run("--completions", shell)
            for word in (
                "tokei",
                "rsort",
                "production",
                "tests",
                "classic",
                "comments",
                "underscores",
                "cbor",
            ):
                assert word in script, (shell, word)
        for invalid in (
            ["-sfiles", "-rcode"],
            ["-c89", "-ojson"],
            ["-ncommas", "-oyaml"],
            ["-l", "folder"],
            ["-o", "xml"],
            ["--streaming", "ndjson"],
            ["--man", "--completions", "bash"],
            ["-c", "-3"],
            ["--unknown"],
        ):
            self.run(*invalid, status=2)
        self.run("missing-file", status=1, message="'missing-file' not found.")
        self.run("-i", "stdin", data="{malformed", status=1, message="Failed to parse input")
        listing = self.run("--languages")
        assert "Language" in listing and "Extensions" in listing
        for name, extension in [("Rattle", "rt"), ("AnTT", "antt"), ("Rust", "rs")]:
            row = next(line for line in listing.splitlines() if line.startswith("┃ " + name + " "))
            assert row.split() == ["┃", name, extension, "┃"], row

    def sources(self):
        self.write("lib/main.rt", "#![dialect(Rust)]\n// program\n\nfn main() {}\n")
        self.write("lib/logic.antt", "-- example\nvalue = 1\n")
        self.write("lib/help.py", "# help\nprint(1)\n")
        self.write("lib/math.rs", "fn math() {}\n")
        self.write("lib/empty.c", "")
        self.write("lib/-foo.py", "print('foo')\n")
        doc = self.report("lib")
        assert set(doc) == {"AnTT", "C", "Python", "Rattle", "Rust", "Total"}, doc
        stats = doc["Rattle"]["reports"][0]
        assert stats == {
            "name": "lib/main.rt",
            "stats": {"blanks": 1, "code": 2, "tests": 0, "comments": 1, "blobs": {}},
        }, stats
        assert doc["Total"]["children"]["Rattle"] == [stats]
        assert doc["Total"]["comments"] == 3
        assert set(self.report("-t=Rust,Rattle", "-t", "AnTT", "lib")) == {
            "Rattle",
            "Rust",
            "AnTT",
            "Total",
        }
        assert set(self.report("-t", "unknown", "lib")) == {"Total"}
        assert set(self.report("-e", "*.py", "-e*.c", "lib")) == {"Rattle", "Rust", "AnTT", "Total"}
        assert "C " not in self.run("lib/empty.c")
        self.write("-index.rt", "fn main() {}\n")
        assert "Rattle" in self.report("--", "-index.rt")

    def ignores(self):
        self.write(".gitignore", "/bazel-*\nnode_modules/\n")
        self.write(".ignore", "omit.py\n")
        self.write(".tokeignore", "temp.py\n")
        for name in ("root", ".hidden", "omit", "temp", "bazel-bin/generated", "node_modules/test"):
            self.write(f"{name}.py", "pass\n")
        elsewhere = self.home / "generated"
        elsewhere.mkdir()
        (elsewhere / "duplicate.py").write_text("pass\n")
        (self.cwd / "linked").symlink_to(elsewhere, target_is_directory=True)

        def names(*args):
            return {Path(row["name"]).stem for row in self.report(*args)["Python"]["reports"]}

        assert names() == {"root"}
        assert names("--hidden") == {"root", ".hidden"}
        assert names("--no-ignore-dot") == {"root", "omit", "temp"}
        assert names("--no-ignore-vcs") == {"root", "generated", "test"}
        assert names("--no-ignore", "--hidden") == {
            "root",
            ".hidden",
            "omit",
            "temp",
            "generated",
            "test",
        }
        self.write("sub/omit.py", "pass\n")
        assert "Python" not in self.report("sub")
        assert names("--no-ignore-parent", "sub") == {"omit"}

    def config_files(self):
        self.write("src/main.rt", "fn main() {}\n")
        self.write("src/.setup.rt", "fn setup() {}\n")
        self.write("src/example.py", "print(1)\n")
        (self.config / "tokei.toml").write_text('columns = 92\ntypes = ["Python"]\nhidden = true\n')
        (self.home / ".tokeirc").write_text('types = ["Rattle"]\n')
        self.write(".tokeirc", 'columns = 104\ntypes = ["Python"]\n')
        self.write("tokei.toml", "hidden = false\n")
        assert len(self.run("src").splitlines()[0]) == 92
        doc = self.report("src")
        assert set(doc) == {"Rattle", "Total"}
        assert len(doc["Rattle"]["reports"]) == 1
        assert len(self.report("--hidden", "src")["Rattle"]["reports"]) == 2
        assert "Python" in self.report("-tPython", "src")
        assert len(self.run("-c112", "src").splitlines()[0]) == 112
        (self.cwd / "tokei.toml").unlink()
        assert len(self.run("src").splitlines()[0]) == 104
        assert set(self.report("src")) == {"Python", "Total"}

    def formats(self):
        self.write("one.rt", "fn a() {}\n")
        self.write("two.rt", "fn b() {}\n")
        self.write("tests.py", "# check\n")
        self.write("empty/unknown.xyzzy", "?\n")
        first = self.report("one.rt")
        for invalid in (
            {"Rattle": first["Rattle"]},
            {**first, "Total": {**first["Total"], "code": 9}},
            {k: {**entry, "code": 2**64 - 1} for k, entry in first.items()},
        ):
            self.run(
                "-i",
                "stdin",
                "empty",
                data=json.dumps(invalid),
                status=1,
                message="Failed to parse",
            )
        for fmt in "json", "yaml", "cbor":
            encoded = self.run("-o", fmt, "one.rt")
            if fmt == "cbor":
                assert bytes.fromhex(encoded).hex() == encoded
            self.write("previous result", encoded)
            assert self.report("-i", "previous result", "empty") == first
            combined = self.report("-i", "stdin", "two.rt", "tests.py", data=encoded)
            assert combined["Total"]["code"] == 2 and combined["Total"]["comments"] == 1
            assert [r["name"] for r in combined["Rattle"]["reports"]] == ["one.rt", "two.rt"]
        assert self.report("-i", json.dumps(first), "empty") == first
        self.run("-v", "empty", message="Unknown extension: xyzzy")
        self.run("-vv", "one.rt", message="DEBUG")
        self.run("-vvv", "one.rt", message="TRACE Counting one.rt")

    def production(self):
        self.write(
            "src/mixed.rt",
            "fn main() {}\n#[cfg(test)]\nmod cases {\n  // only a comment\n  fn helper() {}\n}\n",
        )
        self.write("src/pure.rt", "fn a() {}\nfn b() {}\n")
        self.write("src/tests/all.rt", "// setup\n\nfn helper() {}\n")
        self.write("src/scripts/test_http.py", "import pytest\n# note\n\nassert True\n")
        self.write("src/notes.md", "```rust\n#[test]\nfn snippet() {}\n```\n")
        self.write("src/tests/book.md", "```python\nx = 1\n```\n")
        self.write("empty/ignored.dne", "nothing")
        report = self.report("src")
        expected = {"Rattle": (8, 5), "Python": (2, 2), "Markdown": (0, 0), "Total": (13, 10)}
        assert {k: (v["code"], v["tests"]) for k, v in report.items()} == expected, report
        rows = {row["name"]: row["stats"] for row in report["Rattle"]["reports"]}
        assert rows["src/mixed.rt"]["tests"] == 4
        assert rows["src/tests/all.rt"]["tests"] == 1
        assert rows["src/pure.rt"]["tests"] == 0

        def file_order(column):
            table = self.run("-ftRattle", "--sort", column, "src")
            return [line.split()[0] for line in table.splitlines() if ".rt " in line]

        assert file_order("tests") == ["src/mixed.rt", "src/tests/all.rt", "src/pure.rt"]
        assert file_order("production") == ["src/pure.rt", "src/mixed.rt", "src/tests/all.rt"]
        classic = self.report("--classic", "src")
        assert '"tests":' not in json.dumps(classic)
        assert classic["Total"]["code"] == 13
        restored = self.report("-i", "stdin", "empty", data=json.dumps(classic))
        assert restored["Total"]["code"] == 13 and restored["Total"]["tests"] == 0
        for fmt in ("json", "yaml", "cbor"):
            full = self.run("-o", fmt, "src")
            roundtrip = self.report("-i", "stdin", "empty", data=full)
            assert roundtrip["Total"]["tests"] == 10
            stream = self.run("--streaming", "json", "src/mixed.rt")
            assert json.loads(stream)["stats"]["stats"]["tests"] == 4

    def display(self):
        self.write("sample.py", "# header\nprint(42)\n")
        split = self.run("-f", "sample.py").splitlines()
        assert split[1].split() == [
            "Language",
            "Files",
            "Lines",
            "Production",
            "Test",
            "Comments",
            "Blanks",
        ]
        assert split[3].split() == ["Python", "1", "2", "1", "0", "1", "0"]
        assert split[5].split() == ["sample.py", "2", "1", "0", "1", "0"]
        assert all(len(line) <= 81 for line in split)
        rows = self.run("--classic", "-f", "sample.py").splitlines()
        assert rows == [
            "━" * 81,
            " Language              Files        Lines         Code     Comments       Blanks",
            "━" * 81,
            " Python                    1            2            1            1            0",
            "─" * 81,
            " sample.py                              2            1            1            0",
            "━" * 81,
            " Total                     1            2            1            1            0",
            "━" * 81,
        ], rows
        assert len(self.run("-c40", "sample.py").splitlines()[0]) == 81
        self.write("large.rs", "fn f() {}\n" * 1234)
        for fmt, number in [("commas", "1,234"), ("dots", "1.234"), ("underscores", "1_234")]:
            assert number in self.run("-n", fmt, "large.rs")
        path = "tree/long file name with many spaces and text/code.rt"
        self.write(path, "fn f() {}\n")
        assert " |" + path[-26:] in self.run("--classic", "-f", "tree")
        assert " |" + path[-23:] in self.run("-f", "tree")
        self.write("tree/escape\x1b[31m.rt", "fn f() {}\n")
        assert "\x1b" not in self.run("-f", "tree")
        assert any("\x1b" in r["name"] for r in self.report("tree")["Rattle"]["reports"])
        for name in ("one", "two"):
            self.write(
                "docs/" + "Chapter/" * 12 + name + ".html", "<style>\na { color: red; }\n</style>\n"
            )
        embedded = self.run("-f", "docs").splitlines()
        assert any(row.startswith("-- |") and row.endswith("two.html ") for row in embedded)
        assert all(len(row) <= 81 for row in embedded)
        forced = self.run("sample.py", env={"CLICOLOR_FORCE": "1"})
        assert "\x1b[1;34mLanguage" in forced and "\x1b[1;35mPython" in forced
        assert "\x1b" not in self.run("sample.py", env={"NO_COLOR": "1"})
        self.terminal()

    def terminal(self):
        def display(*args, columns=101, color=True):
            master, slave = os.openpty()
            try:
                tty.setraw(slave)
                fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 24, columns, 0, 0))
                result = subprocess.run(
                    [self.binary, *args],
                    cwd=self.cwd,
                    env=self.env | {"TERM": "xterm", "CLICOLOR": str(int(color))},
                    stdin=subprocess.DEVNULL,
                    stdout=slave,
                    stderr=subprocess.PIPE,
                    timeout=5,
                )
                assert result.returncode == 0 and not result.stderr, result
                # The child has exited and the open slave keeps EOF out of select.
                terminal = b""
                while select.select([master], [], [], 0)[0]:
                    terminal += os.read(master, 4096)
                return terminal.decode()
            finally:
                os.close(slave)
                os.close(master)

        expected = self.run("-c101", "-f", "sample.py", env={"CLICOLOR_FORCE": "1"})
        assert display("-f", "sample.py") == expected
        self.write("types/sample.proto", "message Demo {}\n")
        self.write("types/sample.s", ".text\n")
        self.write("types/sample.rt", "x\n" * 347_014)
        piped = self.run("types")
        assert "GNU Style Assembly" in piped and "Protocol Buffers" in piped
        assert "347014" in piped and "347k" not in piped
        assert 19 <= piped.splitlines()[1].index("Files") <= 22
        for columns in 80, 81, 95, 140, 320:
            shown = display("types", columns=columns)
            for name in ["GNU Style Assembly", "Protocol Buffers"]:
                assert "\x1b[1;35m" + name in shown, shown
            plain = display("types", columns=columns, color=False)
            assert "347014" in plain and "347k" not in plain and "\x1b" not in plain
            header = plain.splitlines()[1]
            assert 19 <= header.index("Files") <= 22, header
            assert len(plain.splitlines()[0]) <= min(columns, 80)
            assert all(len(line) <= columns for line in plain.splitlines())
        # An explicit width is still authoritative, even on a wide terminal.
        assert len(display("-c105", "types", columns=140).splitlines()[0]) == 105
        assert "347014" in display("-f", "types/sample.rt", color=False)
        assert "347014" in display("-nplain", "types/sample.rt")
        assert "347,014" in display("-ncommas", "types/sample.rt")
        assert "347014" in self.run("types/sample.rt", env={"CLICOLOR_FORCE": "1"})
        assert json.loads(display("-ojson", "types/sample.rt"))["Rattle"]["code"] == 347014
        assert "347014" in display("--streaming=simple", "types/sample.rt")

    def streams(self):
        self.write("tiny.py", "print(42)\n")
        report = self.report("tiny.py")["Python"]["reports"][0]
        expected = {"language": "Python", "stats": report}
        assert (
            self.run("--streaming", "JSON", "tiny.py")
            == json.dumps(expected, separators=(",", ":"), sort_keys=True) + "\n"
        )
        split = self.run("--streaming", "simple", "tiny.py").splitlines()
        assert split[0].split()[-5:] == ["lines", "production", "test", "comments", "blanks"]
        assert split[2].split()[-5:] == ["1", "1", "0", "0", "0"]
        output = self.run("--classic", "--streaming", "simple", "tiny.py").splitlines()
        assert (
            output[0]
            == f"#{'language':^10} {'path':^80} {'lines':^12} {'code':^12} {'comments':^12} {'blanks':^12}"
        )
        assert output[1] == " ".join("#" * n for n in [10, 80, 12, 12, 12, 12])
        assert output[2] == f"{'Python':>10} {'tiny.py':<80} {1:>12} {1:>12} {0:>12} {0:>12}"
        reader, writer = os.pipe()
        os.close(reader)
        try:
            result = subprocess.run(
                [self.binary, "--streaming", "json", "tiny.py"],
                cwd=self.cwd,
                env=self.env,
                stdout=writer,
                stderr=subprocess.PIPE,
                timeout=5,
            )
            assert result.returncode == 0 and not result.stderr, result
        finally:
            os.close(writer)


if __name__ == "__main__":
    for case in (
        "commands",
        "sources",
        "ignores",
        "config_files",
        "display",
        "streams",
        "formats",
        "production",
    ):
        with TemporaryDirectory(prefix="tokei-") as root:
            checks = Checks(sys.argv[1], Path(root))
            getattr(checks, case)()
