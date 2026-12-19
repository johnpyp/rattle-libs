# Tokei in Rattle

Count production code, tests, comments and blank lines with the [Rattle Tokei library](../../lib/tokei/README.md). From the repository root, use the [repository toolchain](../../README.md#build) to build the native executable.

```sh
bazelisk build //examples/tokei:tokei
tokei=./bazel-bin/examples/tokei/tokei
"$tokei"
"$tokei" --files --sort tests --types Rattle examples/tokei
"$tokei" --classic --output json examples
"$tokei" -t Rattle,AnTT --num-format commas lib
"$tokei" --streaming json examples
```

With no paths the command scans the current directory. It respects ignore files and skips hidden entries and symlinked subdirectories. The default scan avoids this repository’s Bazel output trees. `--languages` lists the registry, including Rattle (`.rt`) and AnTT (`.antt`).

## Reading the split

**Production** and **Test** add up to all code. Test files such as `tests/main.rt`,
`handler_test.go` and `app.spec.ts` count all their code as tests. Mixed files
can include test-only Rust or Rattle items, JS suites, Python test functions
and test annotations. The split never moves comments or blanks into code.

JSON, YAML and CBOR keep the combined `code` count and include `tests`.
Use `--classic` for the original Code column and upstream wire fields.
Earlier reports import with zero recorded test lines.

## Choose a report

- `--files` adds per-file rows. `--compact` hides embedded-language details. The grand total includes embedded source either way.
- `--sort` orders languages from largest to smallest by `production`, `tests`, `code`, `files`, `lines`, `comments` or `blanks`. `--rsort` reverses the language order. Tokei groups languages with embedded source after ordinary languages unless you choose `--compact`.
- The summary fits its longest language name, headings and exact counts, even through a pipe. Use `-n commas`, `-n dots` or `-n underscores` for digit grouping. Use `--classic` to retain the original fixed layout through a pipe.
- `--columns` sets an explicit table width between 81 and 65,535. `--files` adapts to the terminal. Use `NO_COLOR=1` for plain output or `CLICOLOR_FORCE=1` to force color.
- `--output json`, `--output yaml` and `--output cbor` include file reports, nested languages and the total. CBOR uses lowercase hexadecimal. `--streaming simple` prints a fixed-width header and one row per file. `--streaming json` emits one JSON object per line. Both streaming modes publish only newly counted files.

Combine disjoint scans by passing an earlier report to `--input`. Using the same file in both scans counts it twice.

```sh
"$tokei" -o json lib | "$tokei" -i stdin examples
report=$(mktemp)
"$tokei" -o yaml examples/ripgrep > "$report"
"$tokei" --input "$report" examples/tokei
rm "$report"
```

## Configure searches

Tokei reads `tokei.toml` or, if absent, `.tokeirc` in the configuration directory (`$XDG_CONFIG_HOME` or `$HOME/.config`), home and working directory. Later directories override individual settings. Explicit flags take precedence.

```toml
columns = 100
sort = "lines"
types = ["Rattle", "AnTT"]
hidden = false
treat_doc_strings_as_comments = true
```

Repeat `-e PATTERN` to exclude paths. Use `--hidden` to include dotfiles, `--no-ignore-parent` to skip parent rules, `--no-ignore-dot` to skip `.ignore` and `.tokeignore`, or `--no-ignore-vcs` to skip version control ignores. `--no-ignore` skips all three sources. Use `-v` for unknown extensions, `-vv` for configuration and filtering, and `-vvv` to trace counted files.

## Help and verification

The [flag declaration](src/options.rt) supplies help, Bash, Fish and Zsh completions, and the section 1 manual.

```sh
"$tokei" --help
"$tokei" --completions bash
"$tokei" --man | man -l -
bazelisk test //examples/tokei:all
```

The [command tests](tests/commands.py) use temporary trees, private settings, pipes and a pseudo-terminal. To compare against a separate Tokei 15.0.0 with all formats enabled, run `python3 examples/tokei/tests/compare.py "$tokei" /usr/bin/tokei`. The [comparison](tests/compare.py) runs `--classic` and checks table and stream text, registry entries, report encodings and cross-format imports.

## Caveats / Unsupported

- Command arguments use UTF-8. Tables show control characters visibly and clip file names by grapheme cluster. JSON preserves the original UTF-8 names.
- See the [library caveats](../../lib/tokei/README.md#caveats--unsupported) for test detection, ambiguous filenames, notebook counts and traversal rules.
- Reports containing Rattle or AnTT require a reader that recognizes those names.
- Report order can differ from upstream’s parallel scan. YAML whitespace, help and verbose diagnostics may differ from the reference. The Rattle command retains imported reports when the initial language map is empty.
- This is a hosted, unproved Rattle build. The command adapts [Tokei 15.0.0](https://github.com/XAMPPRocky/tokei/tree/c14f744716272fadeb27a74443cdffa0af35f82f) under the [MIT license](LICENSE-MIT). Copyright © 2016 Erin Power.
