# Rattle libraries

Reusable [Rattle](https://github.com/anthropics/rattle) packages, native
command-line tools and examples. Pick a library under [lib/](lib/), try
its guide, or [export a selection](tools/packages/README.md) for a
separate Bazel project.

## Build

Use x86-64 Linux with AVX2 and glibc 2.34+. Install Git, Bash, GNU
coreutils, GCC, rustup, Python 3 and Bazelisk. From the repository root, run

```sh
tools/bootstrap.sh
bazelisk run //examples/formats
bazelisk test //examples/formats:all
```

[One record, five formats](examples/formats/README.md) reads TOML,
emits YAML and JSON, then round-trips Protobuf and FlatBuffers using the
same typed declaration.

The [bootstrap script](tools/bootstrap.sh) checks out a pinned compiler,
builds it once and links it at `.rattle`. A first build can take several
hours and about 32 GiB of memory. To reuse a built compiler, set
`RATTLE_HOME` to its checkout root at the same revision. Bazel resolves
the toolchains pinned in [MODULE.bazel](MODULE.bazel).

## Use a library

A Rattle workspace next to this checkout can depend on it directly by
adding a local path override in the root `MODULE.bazel`.

```starlark
bazel_dep(name = "rattle_libs")
local_path_override(module_name = "rattle_libs", path = "../rattle-libs")
```

Use labels such as `@rattle_libs//lib/json:rattle_json`. The consuming
workspace selects the compiler and toolchains. To get a complete
workspace with just your selected dependencies, run

```sh
python3 -B tools/packages/pack.py --list
out=$(mktemp -d)
python3 -B tools/packages/pack.py -o "$out/jobs.tar.gz" \
    //lib/json:rattle_json //lib/sqlite:rattle_sqlite
tar -xzf "$out/jobs.tar.gz" -C "$out"
(cd "$out/rattle-libs/example" && tools/bootstrap.sh && bazelisk run //:app)
```

The [package guide](tools/packages/README.md) shows how to bind a JSON
field to a SQLite parameter, use a pinned archive and verify individual
consumers. This selection needs thread-safe SQLite 3.37+ development
files. Every archive lists its own native requirements.

| Task | Starting points |
| --- | --- |
| Work with typed data | [Serde](lib/serde/README.md), [JSON](lib/json/README.md), [CBOR](lib/cbor/README.md), [Protobuf](lib/protobuf/README.md), [JSON Schema](lib/jsonschema/README.md) |
| Build a client or service | [HTTP](lib/http/README.md), [TLS](lib/tls/README.md), [WebSocket](lib/websocket/README.md), [gRPC](lib/grpc/README.md) |
| Store and query data | [SQLite](lib/sqlite/README.md), [PostgreSQL](lib/postgres/README.md), [UUID](lib/uuid/README.md), [datetime](lib/datetime/README.md) |
| Build a user interface | [Rune](lib/rune/README.md), [Rune Kit](lib/rune/kit/README.md), [terminal UI](lib/tui/README.md), [Markdown](lib/markdown/README.md), [Mermaid](lib/mermaid/README.md) |
| Inspect source code | [Diff](lib/diff/README.md), [highlighting](lib/highlights/README.md), [regex](lib/regex/README.md), [Tokei](lib/tokei/README.md) |
| Run a program | [CLI](lib/cli/README.md), [processes](lib/process/README.md), [PsychoScript](lib/psychoscript/README.md) |
| Sign or verify data | [Key formats](lib/cryptography/keys/README.md), [signatures](lib/cryptography/signature/README.md), [JWT](lib/jwt/README.md) |
| Work with bytes | [Encoding](lib/encoding/README.md), [compression](lib/compression/README.md), [digests](lib/digest/README.md), [cryptography](lib/cryptography/README.md) |

## Run the tools

```sh
bazelisk build --config=release //tools/ripgrep:rg //tools/tokei:tokei
bazel-bin/tools/ripgrep/rg --no-config -n 'struct Project' examples/formats
bazel-bin/tools/tokei/tokei --files --sort tests --types Rattle examples/formats
```

[ripgrep](tools/ripgrep/README.md) searches files and streams.
Use `-P` or `--bounded` for [lookaround and backreferences](tools/ripgrep/README.md#choose-a-matcher).
Both engines run in Rattle.
[Tokei](tools/tokei/README.md) separates production and test code and
recognizes Rattle and AnTT. For a graphical example, [render a Rune
switch](lib/rune/README.md) without a display.

```sh
bazelisk build //lib/rune/examples:hello
bazel-bin/lib/rune/examples/hello --scene on --dark --scale 2 --snap /tmp/rattle-switch.png
```

## Test and develop

```sh
bazelisk test //lib/json/...
bazelisk test //... //:extended_tests
```

The extended suite exercises [incremental compilation](tools/dev/README.md),
shell completions, generated Protobuf bindings and an OpenSSL peer.
For a full local run, install the [native libraries](lib/native/README.md)
and the [Rune text](lib/rune/text/README.md#fonts-and-pixels) and
[window host](lib/rune/host/README.md) dependencies. Signatures and
JWT use the [bundled assembly](lib/cryptography/vendor/README.md) on
x86-64-v3 with CPUID. TLS uses OpenSSL. System tests also need PostgreSQL,
OpenSSL, Bash, Fish, Zsh, tmux and Xvfb with XTEST. Tests use temporary
databases, loopback peers and isolated [terminal](tools/screens/README.md)
and [desktop](tools/desktop/README.md) sessions.

For the full list of development packages and required Linux shared
objects, generate the same dependency manifest used by the exporter.

```sh
out=$(mktemp -d)
python3 -B tools/packages/pack.py --all -o "$out/libs.tar.gz"
tar -xOzf "$out/libs.tar.gz" rattle-libs/README.md
```

Builds run locally by default. For a trusted executor, set
`build --config=rbe --remote_executor=grpcs://build.example.org` with
your own address in the ignored `user.bazelrc`. This sends declared
inputs to that executor and requires it to run build and test actions.
The profile selects versioned Linux shared objects and Debian 13 test
fixtures. Use `--config=local` to switch back.

See [Rattle and AnTT references](.agents/skills/README.md) and
[Neovim highlighting](editors/tree-sitter-rattle/README.md). Proof
coverage is per target. For example, the [calendar](lib/datetime/calendar/README.md)
checks day conversion contracts, while the larger datetime library uses
those functions in an unproved build.

## Provenance

Imported code and data keep their licenses, notices and source references
with the relevant packages. See, for example, [Rune](lib/rune/LICENSE),
[Tokei](tools/tokei/LICENSE-MIT) and the [assembly manifests](lib/cryptography/vendor/README.md).
Review the terms for your selection before redistributing it.
