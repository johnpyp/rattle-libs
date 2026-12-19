"""Ask native completion engines for actual candidates, with no user configuration."""

import fcntl
import os
import pty
import subprocess
import sys
import termios
from pathlib import Path
from tempfile import TemporaryDirectory

CASES = {
    "count te": "text",
    "count help te": "text",
    "count text --qu": "--quiet",
    "count text --unit wo": "words",
    "count text --unit=wo": "--unit=words",
    "count text --unit ch": "chars",
    "count text -u chars no": "notes.txt",
    "count completions zs": "zsh",
    "count -q te": "text",
    "count -q text --tr": "--trim",
    "count -qu wo": "words",
    "count text -qu words no": "notes.txt",
    "count -qu words batch sum --tr": "--trim",
    "count -quwords batch sum --tr": "--trim",
    "count --unit=words batch sum --tr": "--trim",
    "count --unit words batch su": "sum",
    "count batch -u words ma": "max",
    "count -q batch sum --unit ch": "chars",
    "count batch sum --qu": "--quiet",
    "count batch sum notes.txt se": "second.txt",
    "count batch sum notes.txt second.txt th": "third.txt",
    "count --unit chars help batch ma": "max",
    "count --js": "--json",
    "count --json pr": "pretty",
    "count --json=pr": "--json=pretty",
    "count -j compa": "compact",
    "count --json --ve": "--version",
    "count --json --unit wo": "words",
    "count --json te": "text",
    "count --json text --tr": "--trim",
    "count --json compact batch su": "sum",
    "count --json help batch su": "sum",
    "count batch -j sum --tr": "--trim",
    "count batch -jpretty sum --tr": "--trim",
    "count text --json pretty no": "notes.txt",
    "count text --json=pretty no": "notes.txt",
    "count text --json=compact --tr": "--trim",
    "count text --json --trim no": "notes.txt",
    "count text --json -- no": "notes.txt",
}


def exercise(root, binary):
    env = {"HOME": str(root), "PATH": os.defpath, "TERM": "xterm", "ZDOTDIR": str(root)}
    for name in ("notes.txt", "second.txt", "third.txt"):
        (root / name).touch()
    for shell in ("bash", "fish", "zsh"):
        script = subprocess.check_output([binary, "completions", shell], env=env, timeout=5)
        (root / f"count.{shell}").write_bytes(script)

    def invoke(*args, **kwargs):
        output = subprocess.check_output(args, env=env, cwd=root, timeout=8, text=True, **kwargs)
        return output.strip().splitlines()

    for line, expected in CASES.items():
        bash = invoke("bash", "--noprofile", "--norc", "-c", r"""
            source ./count.bash
            COMP_WORDS=("$@")
            COMP_CWORD=$(($# - 1))
            _count
            printf '%s\n' "${COMPREPLY[@]}"
        """, "bash", *line.split())
        fish = invoke("fish", "--no-config", "-c",
                      'source ./count.fish; complete -C "$argv[1]"', line)
        assert expected in bash, (line, bash)
        assert expected in [s.split("\t")[0] for s in fish], (line, fish)

    # Readline's default COMP_WORDBREAKS splits an inline value at the equals sign.
    for line, expected in (
        ("count text --unit = wo", ["words"]),
        ("count --json = pr", ["pretty"]),
        ("count --json = te", []),  # '=' rules out the 'text' subcommand.
    ):
        assert invoke("bash", "--noprofile", "--norc", "-c", r"""
            source ./count.bash
            COMP_WORDS=("$@")
            COMP_CWORD=$(($# - 1))
            _count
            printf '%s\n' "${COMPREPLY[@]}"
        """, "bash", *line.split()) == expected

    # Zsh only runs completion widgets inside its interactive line editor.
    zsh = "zsh"
    if executable := os.environ.get("TEST_ZSH"):
        zsh = Path(executable).resolve()
        env["ZSH_PREFIX"] = str(zsh.parent.parent)
        (root / ".zshenv").write_text("""
module_path=("$ZSH_PREFIX"/lib/x86_64-linux-gnu/zsh/5.9)
fpath=("$ZSH_PREFIX"/share/zsh/functions/**/*(/))
""")
    (root / ".zshrc").write_text("""
autoload -Uz compinit
compinit -D
source ./count.zsh
zle-line-init() {
    for item in "${(@f)$(<queries)}"; do
        BUFFER="$item"
        CURSOR=$#BUFFER
        zle complete-word
        print -r -- "$BUFFER"
    done
    exit 0
}
zle -N zle-line-init
""")
    (root / "queries").write_text("\n".join(CASES))

    def terminal():
        os.setsid()
        fcntl.ioctl(0, termios.TIOCSCTTY, 0)

    master, slave = pty.openpty()
    try:
        replies = invoke(zsh, "-i", stdin=slave, stderr=slave, preexec_fn=terminal)
        assert len(replies) == len(CASES)
        for (line, expected), reply in zip(CASES.items(), replies):
            assert reply.strip() == line.rsplit(" ", 1)[0] + " " + expected, (line, reply)
    finally:
        os.close(slave)
        os.close(master)


if __name__ == "__main__":
    with TemporaryDirectory() as directory:
        exercise(Path(directory), Path(sys.argv[1]).resolve())
