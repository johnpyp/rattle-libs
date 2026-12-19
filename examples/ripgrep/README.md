# ripgrep in Rattle

Search source trees, streams and compressed files. The executable implements the [ripgrep 16.0.0](https://github.com/BurntSushi/ripgrep/releases/tag/16.0.0) command in Rattle. Both regex engines use [rattle_regex](../../lib/regex/README.md). The default is linear. `-P` selects bounded matching for lookaround and backreferences.

## Try it

Use the [repository toolchain](../../README.md#build) on x86-64 Linux. Run from the repository root.

```sh
bazelisk build //examples/ripgrep:rg
search=./bazel-bin/examples/ripgrep/rg
"$search" --no-config --files -g '*.rt' --sort path examples/ripgrep
"$search" --no-config -n -C1 'struct Plan' examples/ripgrep/src/plan.rt
printf 'Paris:21\nOslo:16\n' |
  "$search" --no-config -r '$city is $temp' '^(?P<city>\w+):(?P<temp>\d+)$'
```

```text
Paris is 21
Oslo is 16
```

The binary stays in `bazel-bin`. `bazelisk run //examples/ripgrep:dev -- --once` compiles a development copy in `.local/rg`. Omit `--once` to watch for changes. The ordinary Bazel target uses O3. Both binaries use the hosted toolchain without proofs.

## Choose a matcher

`--engine default` handles ordinary regexes. Use `-P`, `--bounded` or
`--engine bounded` to match repeated text or inspect the surrounding
characters. The two commands below each print `blue`.

```sh
printf 'alias=blue-blue\nalias=blue-red\n' |
  "$search" --no-config -Por '$name' '(?<=alias=)(?<name>\w+)-\k<name>$'
printf 'id=blue\nother=red\n' |
  "$search" --no-config --engine auto -o '(?<=id=)\w+'
```

`--engine auto` tries the default compiler first. If it rejects syntax,
the bounded compiler gets the same set of patterns. A compiled-size error
or a failure during matching stops the search without retrying. To force
the bounded interpretation when both engines accept a pattern, use `-P`.
`--no-bounded` restores the default. Later engine settings take precedence.

Use `--regex-work-limit=50000` to cap a single bounded search for the next
match at 50,000 steps. The default is 100,000,000. Steps account for
candidate starts, instructions, byte comparisons, capture tracking and
backtracking. Each subsequent search gets a new allowance. Independent
candidate, depth and memory limits still apply. Use `--max-bytes` for an
input limit. `--regex-size-limit` limits the compiled program for either engine.

## Use it in a pipeline

```sh
printf 'open(ticket)\nclose(ticket)\n' | "$search" --no-config -Po '(?<=open\()\w+'
printf 'foo\nbar\n' | "$search" --no-config --json -U 'foo\nbar'
"$search" --no-config --files -0 -g '*.rt' lib |
  "$search" --no-config --in0 - -l 'impl Default'
```

Exit status is `0` for a match, `1` for no match and `2` for an error. `-q` can finish as soon as it finds a match. `--line-buffered` publishes complete lines from an open pipe. Use `-j1` to preserve input order. Sorting implies serial work. Add `--debug` to see which ignore rule skipped a path or `--trace` to list files as they enter a search.

The [flag guide](src/flags/README.md) covers configuration, short and long help, the manual and generated Bash, Fish, Zsh, PowerShell and Nushell completions. With configuration enabled, `RIPGREP_CONFIG_PATH` supplies arguments before the command line. Use trusted configurations and helper programs. `--pre`, `--hostname-bin` and `-z` can run programs with the caller's environment. For example, `-z` uses gzip for a gzip file and xz for an xz file when the corresponding program is on `PATH`.

## Follow a search

| Concern | Entry point |
| --- | --- |
| Ordered arguments and raw Unix paths | [CLI lexer](../../lib/cli/src/lex.rt), [flag transitions](src/flags/apply.rt), [inputs](src/input.rt) |
| File types, globs and ignore rules | [path selection](src/files.rt), [ignore](../../lib/ignore/README.md), [glob](../../lib/glob/README.md) |
| Native linear and bounded regex engines | [engine choice](src/pattern.rt), [matcher adapters](../../lib/search/regex/README.md) |
| Readers, prefilters and decoders | [filters](src/filter.rt), [processes](../../lib/process/README.md), [input policy](../../lib/search/io/README.md), [memory maps](../../lib/mmap/README.md), [text](../../lib/text/README.md) |
| Context, multiline selection and byte offsets | [worker](src/worker.rt), [search](../../lib/search/README.md) |
| Standard output, statistics and JSON | [output policy](src/plan.rt), [printer](../../lib/printer/README.md), [JSON](../../lib/json/README.md) |

## Verify compatibility

```sh
bazelisk test //examples/ripgrep/...
python3 examples/ripgrep/tests/upstream.py "$search"
python3 examples/ripgrep/tests/compare.py "$search" /usr/bin/rg --seed 17
python3 examples/ripgrep/tests/compare.py "$search" /usr/bin/rg --bounded --strict
python3 examples/ripgrep/tests/printing.py "$search" /usr/bin/rg
python3 examples/ripgrep/tests/benchmark.py "$search" /usr/bin/rg lib --threads 4
```

The [Bazel command tests](tests/commands.py) use temporary directories, real pipes, a pseudo-terminal, redirected files and controlled environments. They exercise the Rattle executable directly. The [upstream runner](tests/upstream.py) fetches [commit 669cb4c7](https://github.com/BurntSushi/ripgrep/tree/669cb4c755db20b26c3af3d923c042ae224c7496) and uses Cargo to build its original integration harness. Set `--source /path/to/ripgrep` for an existing clean checkout. The harness sets `CARGO_BIN_EXE_rg` to the Rattle binary. The [compatibility notes](../../lib/search/verification.md) describe an intentional difference for malformed expressions. Some upstream cases require installed utilities or filesystem features.

The optional [comparison report](tests/compare.py) needs a distinct reference binary. It compares exit status, stdout and stderr for combinations of arguments, binary data and Unicode text. It removes timing values and parses JSON before comparing. The `--bounded` suite exercises 20 expressions with nine option sets and requires a reference supporting `-P`. Use `--verbose` to see the individual cases and `--strict` to stop on a difference. The [printer comparisons](tests/printing.py) also exercise color, hyperlinks and exact JSON formatting.

The [benchmark](tests/benchmark.py) checks file names and per-file counts on a stable source tree before timing. Each reported median includes process startup. Try `.rattle/rattle/compiler` for a larger tree and vary `--threads` to compare serial and parallel runs.

## Practical limits

- On a changing file, use `--no-mmap`. A file truncated during a mapped read can fault. Multiline matching may need the entire input in memory. Parallel output buffers one result per worker. Helper diagnostics retain the first 16 KiB of stderr. The worker limit is 256. The automatic setting uses up to 12 available processors.
- This targets Linux. Debug and trace logging is less detailed than in upstream ripgrep.
- Bounded expressions use native syntax. Recursive patterns and subroutine calls are unsupported. Use `--crlf` or `(?R:...)` to request CRLF behavior unambiguously. Use `--no-unicode` to search arbitrary bytes. Empty matches and invalid UTF-8 can differ from other implementations.
- The tests measure behavior on concrete examples. Differences can remain in inverted searches with context and limits, zero-width matches, and byte statistics on early termination. A help flag in the config prints help even where the reference release panics.

The port, option tables and documentation templates adapt ripgrep and its grep crates under the [MIT license](LICENSE-MIT). Copyright © 2015 Andrew Gallant.
