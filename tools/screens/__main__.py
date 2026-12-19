"""Control named private screens across invocations."""

import argparse
import subprocess
import sys

from tools.screens import Screen
from tools.screens.snapshots import review


def main(argv):
    parser = argparse.ArgumentParser(prog="screen", description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)

    def command(name, help_text):
        action = commands.add_parser(name, help=help_text)
        action.add_argument("name")
        return action

    start = command("start", "start NAME [options] -- PROGRAM [ARGS...]")
    start.add_argument("--width", type=int, default=80)
    start.add_argument("--height", type=int, default=24)
    start.add_argument("--cwd")
    start.add_argument("--env", action="append", default=[], metavar="KEY=VALUE")
    command("send", "send tmux key names").add_argument("keys", nargs="+")
    for action in ("type", "paste"):
        command(action, f"{action} literal text or stdin").add_argument("text", nargs="?")
    wait = command("wait", "print the first screen containing TEXT")
    wait.add_argument("text")
    wait.add_argument("--timeout", type=float)
    resize = command("resize", "resize the pane in cells")
    resize.add_argument("width", type=int)
    resize.add_argument("height", type=int)
    capture = command("capture", "print visible rows or save a PNG").add_mutually_exclusive_group()
    capture.add_argument("--ansi", action="store_true")
    capture.add_argument("--png", metavar="PATH")
    snapshot = command("snapshot", "compare a saved screen or explicitly update it")
    snapshot.add_argument("path")
    snapshot.add_argument("--ansi", action="store_true")
    snapshot.add_argument("--update", action="store_true")
    snapshot.add_argument("--timeout", type=float)
    command("stop", "stop this screen and remove its private files")
    candidates = commands.add_parser("review", help="compare captured snapshots with the checkout")
    candidates.add_argument("archives", nargs="+", metavar="outputs.zip")
    candidates.add_argument("--apply", action="store_true", help="write reviewed changes to existing snapshots")

    program = []
    if argv[:1] == ["start"] and "--" in argv:
        split = argv.index("--")
        argv, program = argv[:split], argv[split + 1 :]
    args = parser.parse_args(argv)
    if args.action == "review":
        review(args.archives, apply=args.apply)
        return
    if args.action == "start":
        if not program:
            parser.error("Use start NAME [options] -- PROGRAM [ARGS...]")
        if any("=" not in pair or pair.startswith("=") for pair in args.env):
            parser.error("Use --env KEY=VALUE for each setting.")
        env = dict(pair.split("=", 1) for pair in args.env)
        Screen(program, width=args.width, height=args.height, cwd=args.cwd, env=env, name=args.name).start()
        return

    term = Screen.attach(args.name)
    if args.action == "send":
        term.send(*args.keys)
    elif args.action in ("type", "paste"):
        text = args.text if args.text is not None else sys.stdin.read()
        (term.paste if args.action == "paste" else term.type)(text)
    elif args.action == "wait":
        sys.stdout.write(term.wait_for(args.text, timeout=args.timeout))
    elif args.action == "resize":
        term.resize(args.width, args.height)
    elif args.action == "capture":
        if args.png:
            term.png(args.png)
        else:
            sys.stdout.write(term.capture(ansi=args.ansi))
    elif args.action == "snapshot":
        term.assert_snapshot(args.path, update=args.update, ansi=args.ansi, timeout=args.timeout)
    elif args.action == "stop":
        term.stop()


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (AssertionError, OSError, ValueError, RuntimeError, subprocess.TimeoutExpired) as exc:
        sys.exit(f"screen: {exc}")
