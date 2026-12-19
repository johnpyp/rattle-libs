"""Exercise the standalone entry point, including parse and handler failures."""

import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory


def exercise(binary, root):
    def run(*args, status=0):
        result = subprocess.run([binary, *args], cwd=root, env={}, capture_output=True, text=True, timeout=5)
        assert result.returncode == status, result
        if status:
            assert not result.stdout
            return result.stderr
        assert not result.stderr
        return result.stdout

    (root / "notes.txt").write_text("One line\nThree more words\n")
    (root / "extra.txt").write_text("Two words\n")
    assert run("text", "notes.txt") == "2 lines\n"
    assert run("text", "-quwords", "notes.txt") == "5\n"
    assert run("text", "--unit=chars", "notes.txt") == "26 chars\n"
    assert run("--unit", "chars", "text", "--trim", "notes.txt") == "25 chars\n"
    assert run("-q", "batch", "-uwords", "sum", "notes.txt", "extra.txt") == "7\n"
    assert run("batch", "max", "notes.txt", "--unit=words", "extra.txt") == "5 words\n"
    assert run("--json", "text", "notes.txt") == '{"lines":2}\n'
    assert run("text", "notes.txt", "--json", "-uwords") == '{"words":5}\n'
    assert run("text", "--json", "--", "notes.txt") == '{"lines":2}\n'
    assert run("batch", "-j", "sum", "notes.txt", "extra.txt") == '{"lines":3}\n'
    pretty = '{\n  "lines": 2\n}\n'
    assert run("--json", "pretty", "text", "notes.txt") == pretty
    assert run("text", "notes.txt", "-jpretty") == pretty
    assert run("text", "notes.txt", "--json=pretty") == pretty
    assert "Choose either --json or --quiet." in run("--json", "text", "notes.txt", "-q", status=1)
    assert "Invalid value for --json." in run("--json=bad", "text", "notes.txt", status=1)
    assert run("help", "batch", "sum") == run("batch", "sum", "--help")
    assert "Global options:" in run("batch", "sum", "--help")
    assert "[choices: lines, words, chars]" in run("help", "text")
    assert "-j, --json [STYLE]" in run("help", "text")
    page = run("man")
    assert r"\fB\-\-json\fP [\fISTYLE\fP]" in page
    assert r"Without a value, uses \fBcompact\fP." in page
    assert run("--version") == "count 1.0\n"
    error = run("text", "--unit", "private", "notes.txt", status=1)
    assert error.startswith("error: Invalid value for --unit.")
    assert "\n\nUsage: count text " in error
    assert "private" not in error
    assert run("text", "missing", status=1) == "Cannot read the file. Choose a readable UTF-8 file.\n"


if __name__ == "__main__":
    with TemporaryDirectory() as directory:
        exercise(Path(sys.argv[1]).resolve(), Path(directory))
