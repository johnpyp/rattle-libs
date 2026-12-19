"""Exercise the public example with isolated home, config and source trees."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def check(binary, root):
    home = root / "home"
    config = root / "config"
    work = root / "work"
    src = work / "src"
    home.mkdir()
    config.mkdir()
    src.mkdir(parents=True)
    env = dict(os.environ, HOME=str(home), XDG_CONFIG_HOME=str(config))

    def scan():
        raw = subprocess.check_output([binary, "src"], cwd=work, env=env, timeout=10)
        output = json.loads(raw)
        reports = {
            row["name"]: row["stats"]
            for key, language in output.items()
            if key != "Total"
            for row in language["reports"]
        }
        return reports

    (src / ".gitignore").write_text("/bazel-*\nnode_modules/\n.rattle/\n")
    (src / ".ignore").write_text("ignored.rt\n")
    (src / ".tokeignore").write_text("private.rt\n")
    for folder in ("bazel-bin", ".rattle", "node_modules", "src/node_modules"):
        generated = src / folder
        generated.mkdir(parents=True)
        (generated / "generated.rt").write_text("generated\n")
    (src / "symlink").symlink_to(src / "bazel-bin", target_is_directory=True)

    for name in ("ignored.rt", "private.rt", ".hidden.rt", "main.rt"):
        (src / name).write_text("// hello\n\nfn main() {}\n")
    (src / "theory.antt").write_bytes("-- notes\n\nlemma\n".encode("utf-16"))
    (src / "script").write_text("#!/usr/bin/env python3\nprint('hello')\n")
    (src / "unknown.ext").write_text("#!/usr/bin/env python3\n")
    visible = {"src/main.rt", "src/theory.antt", "src/script"}
    reports = scan()
    assert reports.keys() == visible, reports
    assert reports["src/theory.antt"] == dict(code=1, comments=1, blanks=1, blobs={})

    (config / "tokei.toml").write_text("hidden = true\nno_ignore_dot = true\n")
    assert scan().keys() == visible | {"src/.hidden.rt", "src/ignored.rt", "src/private.rt"}
    (home / ".tokeirc").write_text("hidden = false\ntypes = ['Rattle']\n")
    assert scan().keys() == {"src/main.rt", "src/ignored.rt", "src/private.rt"}
    (work / ".tokeirc").write_text("no_ignore_dot = false\n")
    assert scan().keys() == {"src/main.rt"}
    (work / "tokei.toml").write_text("no_ignore = true\n")
    reports = scan()
    assert "src/bazel-bin/generated.rt" in reports
    assert "src/symlink/generated.rt" not in reports
    assert "src/.hidden.rt" not in reports


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as workdir:
        check(Path(sys.argv[1]).resolve(), Path(workdir))
