# Rattle highlighting for Neovim

Open a `.rt` file to highlight Rattle, including `#![dialect(Rust)]`, derive
macros and named contracts. Inside clauses, ghost declarations and `prove!`,
Neovim switches to AnTT. The same AnTT parser handles standalone `.antt`
proofs. Kernel `.core.antt` files use a different format and are left alone.

## Install or update

From this directory, run `./nvim.sh install` and open a new Neovim session.
Use `:Inspect` over a token to see its captures or `:InspectTree` to view the
tree. No plugin manager configuration is required.

The Linux build uses Bash, Git, GNU coreutils, a C compiler, Node.js 20+,
npm, Neovim with Tree-sitter ABI 15 and the Tree-sitter CLI (tested with
0.26.5). The script looks for `tree-sitter` on PATH and then in Mason.
Set `TREE_SITTER` to an executable path to override it. The AnTT sources come
from `.rattle` or `RATTLE_HOME` at [the pinned revision](../../tools/bootstrap.sh).
Only a checkout is needed. The build generates the AnTT parser from a copy
in `.build`, keeping the upstream checkout unchanged.

The installer copies both parsers, queries and Lua filetype hooks into
`stdpath("data")/site` for the current `NVIM_APPNAME`. It records checksums
in `stdpath("data")/tree-sitter-rattle.sha256` and refuses to replace or remove
unrelated or edited files. To target a different profile, set `NVIM_APPNAME`
for that command, for example `NVIM_APPNAME=nvim ./nvim.sh install`.

| Command | Effect |
| --- | --- |
| `./nvim.sh test` | Build, run both parser corpora and check a staged runtime in clean headless Neovim. |
| `./nvim.sh install` | Run the tests, install or upgrade, then verify with your normal Neovim configuration. |
| `./nvim.sh verify` | Check filetypes, captures, incremental edits and parsing of this checkout's Rattle and AnTT files. |
| `./nvim.sh uninstall` | Remove the installed files and checksum record for the current profile. |

## Grammar

[grammar.js](grammar.js) extends the MIT-licensed
[tree-sitter-rust](https://github.com/tree-sitter/tree-sitter-rust) grammar
locked in [package-lock.json](package-lock.json). [The scanner](src/scanner.c)
reuses its string and comment handling, tracking braces separately inside
AnTT. The [AnTT grammar and queries](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/antt/editors/tree-sitter)
are Apache-2.0. Macro templates are token trees. Use the Rattle compiler to
expand macros, validate syntax and check proofs.
