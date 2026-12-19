"""Compare the CLI with an installed, all-formats Tokei 15.0.0 binary."""

import argparse
import difflib
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from commands import Fixture


class Compare:
    def __init__(self, program, upstream, root):
        self.port = Fixture(program, root, classic=True)
        self.reference = Fixture(upstream, root)
        assert self.port.binary != self.reference.binary
        assert (
            self.reference.run("-V")
            == "tokei 15.0.0 compiled with serialization support: json, cbor, yaml\n"
        )
        self.total = 0
        self.failures = []

    def check(self, label, expected, actual):
        self.total += 1
        if expected == actual:
            return
        diff = difflib.unified_diff(
            expected.splitlines(True),
            actual.splitlines(True),
            "tokei 15",
            "Rattle",
            n=1,
        )
        self.failures.append((label, "".join(diff)))

    def exact(self, *args, env=None):
        self.check((args, env), self.reference.run(*args, env=env), self.port.run(*args, env=env))

    def tables(self):
        self.exact("-V")
        for paths in (("src",), ("docs",), ("src", "docs")):
            for flags in [(), ("--files",), ("-C",), ("-Cf",), ("--columns=111",), ("-fc37",)]:
                self.exact(*flags, *paths)
            for order in ("-s", "-r"):
                for column in ("lines", "code", "comments", "blanks", "files"):
                    self.exact(order, column, *paths)
                    self.exact("-f", order + column.upper(), *paths)
            for color in ({"CLICOLOR_FORCE": "1"}, {"NO_COLOR": "1"}):
                self.exact("-f", *paths, env=color)
        for fmt in ("plain", "dots", "commas", "underscores"):
            self.exact("-n", fmt, "-f", "large.py")
        self.exact("-t=Python,Markdown", "-tRust", "src", "docs")
        self.exact("-t", "c++", "src")
        self.exact("-t", "unknown", "src")
        self.exact("-e", "*.py", "-e", "*.rs", "src")
        self.exact("-f", "long")
        self.exact("-f", "books")
        self.exact("-Cf", "books")
        self.exact("-f", "src", env={"CLICOLOR_FORCE": "1", "NO_COLOR": "1"})

    def settings(self):
        write = self.port.write
        (self.port.cwd / ".git").mkdir()
        write(".gitignore", "/tree/dependency.py\n")
        write(".ignore", "local.py\n")
        write(".tokeignore", "output.py\n")
        for name in ("main", "local", ".hidden", "output", "dependency"):
            write(f"tree/{name}.py", "pass\n")
        write("tree/lib.rs", "// hello\n")
        for options in (
            (),
            ("--hidden",),
            ("--no-ignore",),
            ("--no-ignore-vcs",),
            ("--no-ignore-dot",),
            ("--no-ignore-parent",),
            ("--hidden", "--no-ignore"),
        ):
            self.exact("-f", *options, "tree")
        (self.port.config / "tokei.toml").write_text("columns = 105\nhidden = true\n")
        (self.port.home / ".tokeirc").write_text('types = ["Python"]\nsort = "comments"\n')
        self.exact("tree")
        write("tokei.toml", "columns = 90\nhidden = false\n")
        self.exact("tree")
        self.exact("-c119", "--hidden", "-sCODE", "-tPython,Rust", "tree")

    def records(self):
        for name in ("src", "docs", "large.py"):
            for mode in ("simple", "json"):
                args = ["--streaming", mode, name]
                # Traversal is parallel upstream. Compare whole records, including
                # whitespace and the presence of a trailing newline.
                ordered = lambda tool: "".join(sorted(tool.run(*args).splitlines(True)))
                self.check(args, ordered(self.reference), ordered(self.port))
            doc = self.reference.run("-ojson", name)
            self.check(("json", name), doc, self.port.run("-ojson", name))
            for fmt in ("yaml", "cbor", "json"):
                theirs = self.reference.run("-o", fmt, name)
                ours = self.port.run("-o", fmt, name)
                if fmt == "cbor":
                    self.check(("hex CBOR", name), theirs, ours)
                # The old CLI validates imported data but drops it when
                # starting from an empty language map. Use the new reader to
                # compare both encodings after decoding and re-encoding.
                self.reference.run("-i", "stdin", "-ojson", "empty", data=ours)
                for encoder, encoded in [("upstream", theirs), ("port", ours)]:
                    decoded = self.port.run("-i", "stdin", "-ojson", "empty", data=encoded)
                    self.check((fmt, encoder, name), doc, decoded)

    def registry(self):
        # Compare the ordered table cells separately from column padding.
        def entries(tool):
            result = []
            for row in tool.run("-l").splitlines()[3:-2]:
                language, extensions = row[1:-1].strip().split("  ", 1)
                if language not in ("AnTT", "Rattle"):
                    # Upstream pads the grape emoji with a zero-width space.
                    result.append((language, extensions.strip().rstrip("\u200b")))
            return json.dumps(result, indent=2)

        self.check("languages", entries(self.reference), entries(self.port))

    def run(self):
        write = self.port.write
        write("empty/no-extension", "")
        write("src/command.rs", "fn main() {\n    // Child\n    start();\n}\n")
        write("src/time.py", "# clock\nprint(42)\n\n")
        write("src/empty.c", "")
        write("src/world.cpp", "/* hi */\nint main() { return 0; }\n")
        write("docs/page.html", "<!DOCTYPE html>\n<style>\na { color: red; }\n</style>\n")
        fence = chr(96) * 3
        write("docs/book.md", f"# Learn\n\n{fence}rust\nfn main() {{}}\n// hello\n{fence}\n")
        write("books/intro.md", "# Contents\n")
        write("books/example.md", f"{fence}rust\nfn main() {{}}\n{fence}\n")
        write("books/more.md", f"{fence}python\nprint(1)\n{fence}\n")
        write("large.py", "print(1)\n" * 1234)
        write("long/very long folder name/another long file name.py", "pass\n")
        self.tables()
        self.records()
        self.registry()
        self.settings()
        for label, diff in self.failures[:4]:
            print(label, diff[:2000])
        passed = self.total - len(self.failures)
        print(f"{passed}/{self.total} comparisons passed")
        if self.failures:
            raise SystemExit(1)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("program")
    parser.add_argument("upstream")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="tokei-compare-") as root:
        Compare(args.program, args.upstream, Path(root)).run()
