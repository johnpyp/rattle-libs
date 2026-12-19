# Drive a TUI with tmux

From the repository root, try the [interactive fixture](fixture.py) with Python 3 and tmux (tested with 3.8a).

```sh
python3 -m tools.screens start menu --width 40 --height 6 -- python3 "$PWD/tools/screens/fixture.py"
python3 -m tools.screens wait menu Ready
python3 -m tools.screens send menu Down
python3 -m tools.screens type menu '東京 λ'
python3 -m tools.screens send menu Enter
python3 -m tools.screens wait menu 'Typed 東京 λ'
printf 'one\ntwo' | python3 -m tools.screens paste menu
python3 -m tools.screens resize menu 60 10
python3 -m tools.screens wait menu '60 × 10'
python3 -m tools.screens capture menu
python3 -m tools.screens capture menu --ansi
python3 -m tools.screens capture menu --png menu.png
python3 -m tools.screens stop menu
```

Use a fresh name per session. `start` passes the arguments after `--` directly to the program. `send` takes tmux key names. `type` and `paste` accept a literal argument or stdin. Only `paste` adds bracketed paste markers when requested by the application. `wait` prints the first matching screen and accepts `--timeout SECONDS` (default 5). A finished program's last screen remains available until `stop`.

## Compare a whole screen

Add `//tools/screens:screens` to a Python target's `deps`. The context manager cleans up even if an assertion fails.

```python
from pathlib import Path
import sys
from tools.screens import Screen

files = Path("tools/screens").resolve()
with Screen([sys.executable, files / "fixture.py"], width=40, height=6) as term:
    term.assert_snapshot(files / "snapshots/ready.txt")
    term.send("Down")
    term.wait_for("> Second")
    term.wait_until(lambda s: "> Second" in s and "> First" not in s, "only Second selected")
    print(term.capture(ansi=True))
```

Comparisons poll for a match until the timeout, then show a unified diff. Text captures include every visible row and a final newline. tmux trims trailing spaces. Use `ansi=True` to compare SGR colors too. A missing snapshot fails the test.

To record a reviewed state, first wait for a distinctive label. Then call `term.assert_snapshot(path, update=True)` or run `python3 -m tools.screens snapshot NAME PATH --update`. Omit `--update` to compare. Review the diff before committing.

Run `bazel test //tools/screens:all` or `python3 -m unittest tools.screens.tests`. The Bazel CLI is `bazel run //tools/screens:screen -- ...`.

## Review a remote test run

Run the same tmux tests on your configured executor with capture enabled.
From the checkout root, preview the result before approving it.

```sh
bazelisk test //tools/screens:screen_test --nocache_test_results \
    --test_env=RATTLE_CAPTURE_SNAPSHOTS=1 --zip_undeclared_test_outputs \
    --remote_download_outputs=toplevel --test_output=errors

archive=bazel-testlogs/tools/screens/screen_test/test.outputs/outputs.zip
python3 -B -m tools.screens review "$archive"
```

Pass several archives to review a batch. Missing archives produce a warning.
When the diffs look right, run both commands below. The second run checks
the approved screens strictly and may replace the previous test outputs.

```sh
python3 -B -m tools.screens review "$archive" --apply
bazelisk test //tools/screens:screen_test --nocache_test_results
```

Capture records only existing `.txt` baselines under a `snapshots/` directory
in the test workspace. Wait for a distinctive label before comparing. The
pane must stay unchanged for 150 ms within the normal timeout. Revisits must
match the first capture. Missing baselines, other assertions and unsettled
screens still fail. Capture never writes to the checkout or permits `--update`.

Review reads the ZIP directly and shows only differences. Approval checks
the batch for conflicting candidates, stale baselines, missing files and
links before changing any file. Use only test data suitable for storage on
the executor. Each captured screen is limited to 1 MiB.

## Caveats / Unsupported

- Each screen uses a private tmux server, socket, work directory, `HOME`, `XDG_STATE_HOME` and `TMPDIR`. The app gets a minimal environment. Supply explicit fixture settings with `--env KEY=VALUE` or `env={...}`. Override the working directory with `--cwd` or `cwd=`. Use absolute paths for file arguments.
- Run trusted programs with fake data. Programs still have the account's filesystem and network permissions. Save results outside the private directory before stopping.
- PNG export via `--png PATH` or `term.png(path)` needs Pillow and DejaVu Sans Mono. Use a host Python with those installed if the Bazel interpreter lacks Pillow. The renderer uses tmux's colors, an xterm palette for indexed colors and Noto Sans Mono CJK when available. Complex emoji and missing glyphs can differ from your terminal. Use text snapshots for assertions.
