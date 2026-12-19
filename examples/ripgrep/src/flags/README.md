# ripgrep command-line compatibility

From the repository root, try the same file with ordered context settings, then inspect the help and completion output.

```sh
bazelisk build //examples/ripgrep:rg
binary=./bazel-bin/examples/ripgrep/rg
"$binary" --no-config -A1 -C3 'struct Flag' examples/ripgrep/src/flags.rt
"$binary" -h
"$binary" --help
"$binary" --generate complete-fish | fish -n
```

`-A1` sets the trailing context explicitly. `-C3` fills in three leading lines and leaves that explicit setting alone. Other flags replace earlier settings, reset a whole group or accumulate in order. The [parser](../flags.rt) uses the [shared lexer](../../../../lib/cli/src/lex.rt) to consume these transitions as they occur. File names retain their original bytes.

`RIPGREP_CONFIG_PATH` supplies one argument per line. Empty lines and lines starting with `#` after trimming are skipped. Put `--regexp` and a pattern containing spaces on separate lines. The command line follows the configuration. Explicit help, version and `--no-config` requests skip that file. A help request in the file itself prints help safely.

## Maintaining the declarations

The 107 flags in [definitions.rt](definitions.rt) include 42 short names, 41 negations and two aliases. [apply.rt](apply.rt) implements their effects. [docs.rt](docs.rt) and [complete.rt](complete.rt) generate help, a manual and five completion formats. The executable embeds the templates and descriptions at compile time.

[refresh.py](refresh.py) imports metadata and templates from the [ripgrep 16.0.0 source tree](https://github.com/BurntSushi/ripgrep/tree/669cb4c755db20b26c3af3d923c042ae224c7496/crates/core/flags) under its [MIT license](../../LICENSE-MIT). It runs only when checking or regenerating these files. It replaces the upstream engine options, help and Zsh entries with the native bounded matcher and its per-search work limit.

```sh
python3 examples/ripgrep/src/flags/refresh.py --check /path/to/ripgrep
bazelisk test //lib/cli:rattle_cli_test //examples/ripgrep:rg_test
```

Omit `--check` to regenerate. When updating the upstream pin, review both the [ordered transitions](apply.rt) and [test cases](tests.rt). New enum variants require an explicit decision in the parser.
