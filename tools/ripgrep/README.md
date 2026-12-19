# ripgrep in Rattle

Search source trees, streams and compressed files. The executable implements the [ripgrep 16.0.0](https://github.com/BurntSushi/ripgrep/releases/tag/16.0.0) command in Rattle. Its default matcher is [rattle_regex](../../lib/regex/README.md). `-P` selects the system PCRE2 library. `--engine auto` first tries the native engine.

## Try it

Use the [repository toolchain](../../README.md#build) on x86-64 Linux. Install PCRE2's 8-bit development library with Unicode support. Run from the repository root.

```sh
bazelisk build //tools/ripgrep:rg
search=./bazel-bin/tools/ripgrep/rg
"$search" --no-config --files -g '*.rt' --sort path tools/ripgrep
"$search" --no-config -n -C1 'struct Plan' tools/ripgrep/src/plan.rt
printf 'Paris:21\nOslo:16\n' |
  "$search" --no-config -r '$city is $temp' '^(?P<city>\w+):(?P<temp>\d+)$'
```

```text
Paris is 21
Oslo is 16
```

The binary stays in `bazel-bin`. `bazelisk run //tools/ripgrep:dev -- --once` compiles a development copy in `.local/rg`. Omit `--once` to watch for changes. The ordinary Bazel target uses O3. Both binaries use the hosted toolchain without proofs.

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
| Native and PCRE2 regex engines | [engine choice](src/pattern.rt), [native](../../lib/search/regex/README.md), [PCRE2](../../lib/search/pcre2/README.md) |
| Readers, prefilters and decoders | [filters](src/filter.rt), [processes](../../lib/process/README.md), [input policy](../../lib/search/io/README.md), [memory maps](../../lib/mmap/README.md), [text](../../lib/text/README.md) |
| Context, multiline selection and byte offsets | [worker](src/worker.rt), [search](../../lib/search/README.md) |
| Standard output, statistics and JSON | [output policy](src/plan.rt), [printer](../../lib/printer/README.md), [JSON](../../lib/json/README.md) |

## Verify compatibility

```sh
bazelisk test //tools/ripgrep/...
python3 tools/ripgrep/tests/upstream.py "$search"
python3 tools/ripgrep/tests/upstream.py --native-only "$search"
python3 tools/ripgrep/tests/compare.py "$search" /usr/bin/rg --seed 17
python3 tools/ripgrep/tests/printing.py "$search" /usr/bin/rg
python3 tools/ripgrep/tests/benchmark.py "$search" /usr/bin/rg lib --threads 4
```

The [Bazel command tests](tests/commands.py) use temporary directories, real pipes, a pseudo-terminal, redirected files and controlled environments. They exercise the Rattle executable directly. The [upstream runner](tests/upstream.py) fetches [commit 669cb4c7](https://github.com/BurntSushi/ripgrep/tree/669cb4c755db20b26c3af3d923c042ae224c7496) and uses Cargo to build its original integration harness. Set `--source /path/to/ripgrep` for an existing clean checkout. Both runs set `CARGO_BIN_EXE_rg` to the Rattle binary. The default harness also repeats applicable tests with `--pcre2`. Some upstream cases require installed utilities or filesystem features.

The optional [comparison report](tests/compare.py) needs a distinct reference binary. It compares exit status, stdout and stderr for combinations of arguments, binary data and Unicode text. It removes timing values and parses JSON before comparing. Use `--verbose` to see the individual cases and `--strict` to stop on a difference. The [printer comparisons](tests/printing.py) also exercise color, hyperlinks and exact JSON formatting.

The [benchmark](tests/benchmark.py) checks file names and per-file counts on a stable source tree before timing. Each reported median includes process startup. Try `.rattle/rattle/compiler` for a larger tree and vary `--threads` to compare serial and parallel runs.

## Practical limits

- On a changing file, use `--no-mmap`. A file truncated during a mapped read can fault. Multiline matching may need the entire input in memory. Parallel output buffers one result per worker. Helper diagnostics retain the first 16 KiB of stderr. The worker limit is 256. The automatic setting uses up to 12 available processors.
- This targets Linux. PCRE2 version and JIT support depend on the linked library. PCRE2 results can differ across versions on malformed UTF-8. Debug and trace logging is less detailed than in upstream ripgrep.
- The tests measure behavior on concrete examples. Differences can remain in inverted searches with context and limits, zero-width matches, and byte statistics on early termination. A help flag in the config prints help even where the reference release panics.

The port, option tables and documentation templates adapt ripgrep and its grep crates under the [MIT license](LICENSE-MIT). Copyright © 2015 Andrew Gallant.
