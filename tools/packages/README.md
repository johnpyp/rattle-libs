# Use Rattle libraries in another Bazel project

```sh
python3 tools/packages/pack.py -o /tmp/jobs.tar.gz \
    //lib/json:rattle_json //lib/sqlite:rattle_sqlite
```

**Already using Rattle?** Paste the printed `bazel_dep` and
`archive_override` into your root `MODULE.bazel`. Bazel reads the archive
directly and checks its SHA-256 digest. If you move the archive, change
the URL. Add the labels you import to your program's `deps`, for example
`@rattle_libs//lib/json:rattle_json` and `@rattle_libs//lib/sqlite:rattle_sqlite`.
SQLite requires `cc_deps = []` on the binary and thread-safe SQLite 3.37+
development files.

**Starting a new project?** Extract the archive in a clean directory on
x86-64 Linux. The example already declares your chosen libraries and the
required toolchains. Its sibling source module contains the selected dependency graph.

```sh
work=$(mktemp -d)
tar -xzf /tmp/jobs.tar.gz -C "$work"
cd "$work/rattle-libs/example"
tools/bootstrap.sh
bazelisk run //:app
```

The exported [bootstrap script](../bootstrap.sh) shares the checkout's
[compiler cache](../compiler/README.md). A fresh machine downloads the
pinned compiler and verifies it before use. Set `RATTLE_HOME` to reuse
your own build. See the archive's `README.md` for native dependencies.

Replace `src/main.rt` in the example. This program binds a JSON field to
a SQL parameter.

```rattle
#![dialect(Rust)]

use rattle_json::{Serde, from_str};
use rattle_sqlite::{Bind, Db, DbResult};

#[derive(Serde)]
struct Job {
    retries: i64,
}

fn main() -> DbResult<()> {
    let job: Job = from_str(r#"{"retries":3}"#).unwrap();
    let db = Db::open(":memory:")?;
    let next = db.query_one("SELECT ? + 1", &[Bind::Int(job.retries)], |row| row.int(0))?;
    assert_eq!(next, Some(4));
    Ok(())
}
```

## Work from a sibling checkout

To test edits in a local clone, an existing Rattle project can use this
override in the root `MODULE.bazel` in place of the archive snippet.

```starlark
bazel_dep(name = "rattle_libs")
local_path_override(module_name = "rattle_libs", path = "../rattle-libs")
```

Use the same `@rattle_libs//lib/...` labels. The consuming workspace chooses
the compiler, nightly toolchain and native link settings. Start from the
generated example if you need those declarations. See the [repository
module](../../MODULE.bazel) for the pinned versions. Only the archive
snippet pins the selected source bytes.

The full checkout also exposes `@rattle_libs//examples/ripgrep:rg` and
`@rattle_libs//examples/tokei:tokei` as executables. A Bazel test can list
either in `data` and pass its `$(rootpath …)` as an argument. The source
archives contain the requested libraries and their build tools only.

## Select libraries

- `python3 tools/packages/pack.py --list` prints the public labels.
- `python3 tools/packages/pack.py --all -o /tmp/all.tar.gz` includes them all.
- To add libraries, pack all desired labels together. Their shared
  dependencies appear once. Replace your override with the new one.

Pack from a checkout prepared with `tools/bootstrap.sh`, using Python 3.9+
and Bazelisk. One Bazel query identifies sources, data, proofs, native
shims, assembly and build tools. The archive keeps library guides, license
notices and assembly manifests. Check redistribution rights before publishing.

## Export a Linux text renderer

```sh
python3 -B tools/packages/pack.py -o /tmp/text.tar.gz //lib/rune/text:rune_text
tar -xOzf /tmp/text.tar.gz rattle-libs/README.md
```

The guide lists the exact Linux shared libraries used by this selection.
The text renderer includes the bundled fonts, their notices and the private
geometry package. Its Pango and Cairo bindings need the named shared objects
where the program links and runs. Keep `cc_deps = []` on the consuming
binary. Add `//lib/rune/host:rune_host` separately for the SDL2 window host.

Use `@rattle_libs//lib/rune/text:rune_text` in `deps`. A consumer can measure
text without opening a window.

```rattle
#![dialect(Rust)]

use rune_text::{Layout, Point, TextStyle};

fn main() {
    let line = Layout::new("Map legend", TextStyle::new(18., 400.), None);
    let word = line.word_at(line.hit_test(Point::new(4., 4.)));
    assert_eq!(&line.text()[word.clone()], "Map");
    assert!(!line.selection(word).is_empty());
}
```

## Generate bindings in your project

Export `//lib/protobuf/codegen:rattle_protobuf_codegen` for message bindings
and the standalone plugin, or `//lib/grpc/services:rattle_grpc_services`
for typed RPCs. Both provide the [generator rule](../../lib/protobuf/codegen/README.md).

```starlark
load("@rattle_libs//lib/protobuf/codegen:defs.bzl", "rattle_proto_library")

rattle_proto_library(
    name = "weather_pb",
    descriptor = "weather.pb",
    grpc = True,
)
```

Add `:weather_pb` and `@rattle_libs//lib/grpc/services:rattle_grpc_services`
to the caller. A descriptor set with all imports needs no host `protoc`.

## Verify an export

Run `python3 -B tools/packages/check.py` with a built compiler, cached Bazel
dependencies and Python with `tarfile` extraction filters. It builds one
archive per public library with repository downloads disabled. It checks
the selected sources, data, notices, Linux bindings and linked SHA-256
routines, and compares repeated exports byte for byte. It runs the SQL,
digest, [generated message](messages.rt), typed RPC and [combined](smoke.rt)
programs in isolated workspaces. The combined program runs once against
the checkout and once against the exported sources. It shapes Unicode
text and renders a formula to an in-memory PNG. A separate [headless Rune
consumer](rune.rt) checks that bundled fonts, the generated syntax engine,
SVG decoding, source editing and PNG rendering work without a window host
or GPU package. The checkout test also runs the original ripgrep and
Tokei command suites from the downstream workspace.

The checker compiles a representative example for each public library,
private package and supplementary guide with Rattle code, plus the remaining
complete programs. A public example that imports only the library and its
dependencies builds from that library's individual archive. Additional examples
and guides using another library, such as JSON for a Serde adapter, build
from the complete archive. An internal example that requires a private
dependency compiles inside its own package in a disposable extraction.
The checker preserves the library's visibility.

- `--protoc` compiles imported source files with the pinned compiler from
  Bazel's repository cache. Populate it with
  `bazelisk fetch @fixture_protoc//:bin/protoc` before going offline.
- `--loopback` tests TLS, the pooled HTTP/1.1 and HTTP/2 client, and
  WebSocket peers with fresh local certificates. It also runs the four
  TLS and WebSocket guide programs. It requires the `openssl` command.
- `--proofs` builds the exported libraries that carry proofs and reports their count.

The isolated workspaces build and test locally by default. For a trusted
remote executor, set `RBE_EXECUTOR` to its URL and run

```sh
python3 -B tools/packages/check.py --remote-executor "$RBE_EXECUTOR" \
    --protoc --proofs --loopback
```

This sends build and test inputs to that executor, including the compiler.
The worker needs the native libraries, Python 3, GNU binutils and any tools
used by the selected tests. Loopback connections stay on the worker.
The archive contains no executor address.

## Write a library guide

For an edit to examples, compile the guides together in one extracted
archive. This skips the separate one-library builds and runtime tests.

```sh
python3 -B tools/packages/check.py --guides-only
```

Include a `rattle` or `rust` code fence with a complete `fn main()` that
imports the library. The checker compiles a complete program exactly as
written in a `.rt` file. Include `#![dialect(Rust)]` when the program needs
Rust-dialect behavior. The fence label alone does not change dialects.

A shared README needs a complete example for each public target. Prefer
an example that works with only that target and its dependencies. Private
packages may demonstrate their parent API. Include a
`## Caveats / Unsupported` section. The checker reports missing examples
and sections. Supplemental chapters can demonstrate a helper function or
standalone statements. The checker supplies an entry point and defaults
these fragments to the Rust dialect.

If a string contains a Markdown block, enclose the program in a longer
fence. For example, four backticks can enclose a raw string with lines of
three backticks. Tilde fences work too. Run
`bazelisk test //tools/packages:guides_test` to test example extraction.

## Caveats / Unsupported

- The exported module contains production dependencies and documentation.
  Links to development targets, fixtures, data generators and test commands
  refer to this checkout. Examples using extra libraries require selecting
  those libraries explicitly.
- Examples selected from guides are compiled. Some require caller inputs,
  a display or a service. Run the library's own tests for behavior.
- The generated consumer targets x86-64 Linux. Neither system libraries nor
  the Rattle compiler ship inside the archive. A remote executor also needs
  the selected native dependencies.
