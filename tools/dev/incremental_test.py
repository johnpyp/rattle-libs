"""Compare a hosted development session to its Bazel-built program."""

import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import tempfile


def exercise(driver, program, work):
    # Only these runfiles belong to editable crates. Generated inputs and
    # compiler binaries stay in their original places under runfiles.
    for root in ("lib", "examples/tokei"):
        shutil.copytree(root, work / root, copy_function=shutil.copyfile)
    options = work / "examples/tokei/src/options.rt"
    initial = options.read_text()
    output = work / ".local/tokei"
    env = {"PATH": os.defpath, "HOME": str(work), "BUILD_WORKSPACE_DIRECTORY": str(work)}
    log = work / "compiler.log"

    def help_text(binary):
        return subprocess.check_output([binary, "--help"], env=env, timeout=10)

    with log.open("wb") as errors, subprocess.Popen(
        [driver, "--incremental"],
        env=env,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=errors,
        bufsize=0,
    ) as session:
        def ready(status=b"ok\n"):
            if not select.select([session.stdout], [], [], 90)[0]:
                session.kill()
                raise AssertionError("No compiler response\n" + log.read_text()[-4096:])
            actual = session.stdout.readline()
            assert actual == status, (actual, log.read_text()[-4096:])
            assert output.is_file() == (status == b"ok\n")

        def rebuild(source, status=b"ok\n"):
            options.write_text(source)
            session.stdin.write(b"\n")
            ready(status)

        ready()
        expected = help_text(program)
        assert help_text(output) == expected
        rebuild("broken source\n", b"failed\n")
        assert "broken source" in log.read_text()

        # The link step also has to reject an import absent from the
        # native image. A stale executable must never survive that failure.
        main = work / "examples/tokei/src/main.rt"
        command = main.read_text()
        main.write_text(command.replace(
            "fn main() -> u8 {",
            'unsafe extern "C" { fn fixture_missing_import(); }\n'
            "fn main() -> u8 { unsafe { fixture_missing_import(); }",
        ))
        rebuild(initial, b"failed\n")
        assert "fixture_missing_import" in log.read_text()
        main.write_text(command)

        rebuild(initial.replace('name = "tokei"', 'name = "updated"'))
        assert b"Usage: updated" in help_text(output)
        rebuild(initial)
        assert help_text(output) == expected
        session.stdin.close()
        assert session.wait(timeout=10) == 0


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as folder:
        exercise(sys.argv[1], sys.argv[2], Path(folder).resolve())
