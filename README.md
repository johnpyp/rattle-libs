# Rattle libraries

On [x86-64 Linux](#build), run `tools/bootstrap.sh && bazelisk run //examples/formats`
to try five formats with the prebuilt [Rattle](https://github.com/anthropics/rattle)
compiler. You can also [import a library](#use-a-library) into your own project.

## Examples

We ported ripgrep and Tokei to exercise these libraries in real
command-line applications. [Run the examples](#run-the-examples).

- [ripgrep](examples/ripgrep/README.md) — Search files and streams with regular expressions.
- [Tokei](examples/tokei/README.md) — Count production and test lines by language.
- [Formats](examples/formats/README.md) — Read TOML and write YAML, JSON, Protobuf and FlatBuffers.
- [Rune switch](lib/rune/examples/hello.rt) — Toggle a switch in a window or save it as a PNG.

## Libraries

Each entry links to a guide. For individual Bazel targets, including
adapters and codecs, run `python3 -B tools/packages/pack.py --list`.
The [native linking guide](lib/native/README.md) lists system dependencies.

### Data formats

- [Serde](lib/serde/README.md) — Derive encoders, decoders and type descriptions together.
- [CBOR](lib/cbor/README.md) — Encode typed records and read dynamic CBOR values.
- [FlatBuffers](lib/flatbuffers/README.md) — Build binary tables and read them without copying.
- [JSON](lib/json/README.md) — Read typed records, edit documents and stream NDJSON.
- [JSON Schema](lib/jsonschema/README.md) — [Derive schemas](lib/jsonschema/derive/README.md) and validate Draft 2020-12 data offline.
- [Protobuf](lib/protobuf/README.md) — Encode records directly or [generate bindings](lib/protobuf/codegen/README.md) from schemas.
- [TOML](lib/toml/README.md) — Read and write typed settings with precise error locations.
- [YAML](lib/yaml/README.md) — Read and write YAML 1.2 documents and typed records.

### Application data and storage

- [Date and time](lib/datetime/README.md) — Calculate durations and convert between time zones.
- [Dotenv](lib/dotenv/README.md) — Parse `.env` files without changing the process environment.
- [Metadata](lib/metadata/README.md) — Validate and patch size-limited JSON annotations.
- [UUID](lib/uuid/README.md) — Generate and parse UUIDs, including sortable Base62 IDs.
- [SQL](lib/sql/README.md) — Build parameterized queries for SQLite and PostgreSQL.
- [PostgreSQL](lib/postgres/README.md) — Bind query parameters and read results through cursors.
- [SQLite](lib/sqlite/README.md) — Execute statements, query rows and manage transactions.

### Networking and telemetry

- [HTTP](lib/http/README.md) — Pool HTTP/1.1 and HTTP/2 connections or serve HTTP/1.1.
- [HTTP/1.1](lib/http1/README.md) — Parse messages and manage client or server connections.
- [HTTP/2](lib/http2/README.md) — Multiplex streams with flow control and optional [TLS](lib/http2/tls/README.md).
- [HPACK](lib/hpack/README.md) — Compress and decompress HTTP/2 headers.
- [TLS](lib/tls/README.md) — Add client or server TLS to a connected TCP socket.
- [gRPC](lib/grpc/README.md) — Run unary and streaming RPCs with [typed services](lib/grpc/services/README.md) over HTTP/2.
- [WebSocket](lib/websocket/README.md) — Exchange framed messages over streams or [HTTP/2](lib/websocket/http2/README.md).
- [OpenTelemetry](lib/otel/README.md) — Export traces, metrics and logs over OTLP/HTTP.

### Numbers, bytes and cryptography

- [Big integers](lib/bigint/README.md) — Compute with signed integers of arbitrary precision.
- [Bitflags](lib/bitflags/README.md) — Define typed integer masks that preserve unknown bits.
- [Encoding](lib/encoding/README.md) — Convert bytes to and from Base64 and hexadecimal.
- [Compression](lib/compression/README.md) — Stream DEFLATE, zlib, gzip and [Zstandard](lib/compression/zstd/README.md) data.
- [Digest](lib/digest/README.md) — Compute checksums and hashes as bytes arrive.
- [Cryptography](lib/cryptography/README.md) — Encrypt data, read [keys](lib/cryptography/keys/README.md) and [sign messages](lib/cryptography/signature/README.md).
- [JWT](lib/jwt/README.md) — Sign tokens and verify signatures and claims against a policy.

### Text and Unicode

- [Collation](lib/collation/README.md) — Compare Unicode text and generate reusable sort keys.
- [Compact strings](lib/compact_str/README.md) — Store short text inline or borrow static strings.
- [Emoji](lib/emoji/README.md) — Resolve shortcodes and suggest completions as you type.
- [Grapheme](lib/grapheme/README.md) — Split Unicode text into graphemes, words and sentences.
- [Normalization](lib/normalization/README.md) — Normalize Unicode across UTF-8 stream boundaries.
- [Text codecs](lib/text/README.md) — Convert streams between Unicode and legacy encodings.
- [Width](lib/width/README.md) — Measure the display columns occupied by Unicode text.

### Search and source code

- [Diff](lib/diff/README.md) — Compare text, parse patches and align edits side by side.
- [Glob](lib/glob/README.md) — Match shell patterns against paths, even non-UTF-8 names.
- [Highlights](lib/highlights/README.md) — Highlight snippets and update syntax ranges after edits.
- [Ignore](lib/ignore/README.md) — Walk files using ignore rules, overrides and type filters.
- [Regex](lib/regex/README.md) — Run linear or bounded searches over text and bytes.
- [Search](lib/search/README.md) — Find matching records and context in byte streams.
- [Printer](lib/printer/README.md) — Format search results as text, counts or JSON.
- [Tokei](lib/tokei/README.md) — Count production, test and comment lines by language.

### Interfaces, documents and graphics

- [Crossterm](lib/crossterm/README.md) — Read terminal input and emit ANSI commands on Linux.
- [TUI](lib/tui/README.md) — Compose Ratatui-style widgets with incremental screen updates.
- [Terminal text](lib/terminal_text/README.md) — Replace control characters and fit labels to cells.
- [Kasuari](lib/kasuari/README.md) — Solve linear constraints incrementally with Cassowary.
- [Rune](lib/rune/README.md) — Build native or headless interfaces with [Rune Kit](lib/rune/kit/README.md) controls.
- [LaTeX](lib/latex/README.md) — Render TeX math in terminal columns or as [images](lib/latex/image/README.md).
- [Markdown](lib/markdown/README.md) — Render CommonMark as HTML or stream it to a terminal.
- [Mermaid](lib/mermaid/README.md) — Draw Unicode diagrams to fit a chosen width.
- [Media](lib/media/README.md) — Decode, resize and encode raster images and animations.
- [SVG](lib/svg/README.md) — Parse and rasterize SVG and compressed SVGZ graphics.

### Command lines and operating systems

- [CLI](lib/cli/README.md) — Derive parsers, help and shell completions from typed fields.
- [D-Bus](lib/dbus/README.md) — Call Linux bus services and expose objects to clients.
- [Eventfd](lib/eventfd/README.md) — Send pollable notifications and semaphore permits on Linux.
- [Memory maps](lib/mmap/README.md) — Borrow bytes from mapped files or anonymous memory.
- [Process](lib/process/README.md) — Run commands with deadlines, cancellation and live output.
- [Watch](lib/watch/README.md) — Detect filesystem changes by comparing snapshots.

### Scripting and agent records

- [PsychoScript](lib/psychoscript/README.md) — Run resumable JavaScript and TypeScript with limits.
- [ATIF](lib/atif/README.md) — Read and write agent trajectories with tool calls and metrics.
- [ATRF](lib/atrf/README.md) — Render an ATIF trajectory as a readable Markdown transcript.

## Build

Use x86-64 Linux with AVX2, glibc 2.34+, Git, Bash, GNU coreutils,
`flock`, tar, XZ, GCC, Python 3 and Bazelisk. Public downloads use curl.
For a private release, sign in to the GitHub CLI with `gh auth login`.

```sh
tools/bootstrap.sh
bazelisk run //examples/formats
bazelisk test //examples/formats:all
```

[One record, five formats](examples/formats/README.md) reads TOML,
emits YAML and JSON, then round-trips Protobuf and FlatBuffers using the
same typed declaration.

[Bootstrap](tools/bootstrap.sh) fetches the pinned standard library and Bazel
rules. It verifies the [release archive and compiler](tools/compiler/README.md)
with SHA-256, then links the cached checkout at `.rattle`. Bazel downloads
its toolchains and builds the libraries on first use.

Set `RATTLE_HOME` to reuse an existing build at the same revision. For a
separate source build, run `tools/bootstrap.sh --from-source` with rustup
installed. This optional build can take hours and needs about 32 GiB of RAM.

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

## Run the examples

Run the [formats example](examples/formats/README.md) with
`bazelisk run //examples/formats`. Then use both ports on its source
files to find the record declaration and count the Rattle code.

```sh
bazelisk build --config=release //examples/ripgrep:rg //examples/tokei:tokei
bazel-bin/examples/ripgrep/rg --no-config 'struct Project' examples/formats/src
bazel-bin/examples/tokei/tokei --types Rattle examples/formats/src
```

Run `bazelisk test //examples/...` to check both ports and the formats example.
For [lookaround and backreferences](examples/ripgrep/README.md#choose-a-matcher), pass `-P` or
`--bounded` to ripgrep. Both regex engines run in Rattle.

For a graphical example, [render a Rune switch](lib/rune/README.md)
without a display.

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

## License

Original work in this repository is available under your choice of the
[MIT License](LICENSE-MIT) or the [Apache License, Version 2.0](LICENSE-APACHE)
(`MIT OR Apache-2.0`).

Imported code and data keep their licenses, notices and source references
with the relevant packages. See, for example, [Rune](lib/rune/LICENSE),
[ripgrep](examples/ripgrep/LICENSE-MIT), [Tokei](examples/tokei/LICENSE-MIT) and
the [assembly manifests](lib/cryptography/vendor/README.md).
Review the terms for your selection before redistributing it.
