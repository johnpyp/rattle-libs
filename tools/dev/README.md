# Incremental Rattle builds

From the repository root, start a compiler session and leave it running.

```sh
bazelisk run //examples/tokei:dev
```

After `ok`, run `./.local/tokei --help` in another terminal. Save
[options.rt](../../examples/tokei/src/options.rt) and rerun the executable to see your
edit. Press Ctrl-C to stop watching. The first run builds the driver and
its compiler tables from the [pinned sources](../bootstrap.sh).

| Target | Output | Driver |
| --- | --- | --- |
| `//examples/tokei:dev` | `.local/tokei` | Hosted |
| `//examples/ripgrep:dev` | `.local/rg` | Hosted |
| `//lib/json/examples:dev` | `.local/queue` | Standalone |
| `//lib/http1/examples:dev` | `.local/roundtrip` | Standalone |
| `//lib/websocket/examples:dev` | `.local/roundtrip` | Hosted |
| `//lib/otel/examples:dev` | `.local/otel_demo` | Hosted |

To build once, run `bazelisk run //examples/tokei:dev -- --once`.
Use `--incremental` in place of `--once` to rebuild on each line of
stdin until EOF. Every round writes `ok` or `failed` to stdout and
diagnostics to stderr. A failed round removes the executable, so a
subsequent invocation cannot launch stale code.

## Add a session

In the same BUILD file as a `rattle_binary` named `app`, add the load
alongside the other imports and declare a session for the binary.

```starlark
load("//tools/dev:session.bzl", "rattle_session")

rattle_session(
    name = "dev",
    program = ":app",
    hosted = True,
)
```

Set `hosted = True` for programs built with `cc_deps`. The default uses
the [upstream driver](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/compiler/cli/rattle/src/build/executable.rt)
for standalone programs. The [Bazel rule](session.bzl) walks the program's
crate dependencies to find editable source files and generated runfiles.

The [hosted driver](src/build.rt) keeps the incremental frontend and one
compiled object per crate in memory. The [writer](src/build/executable.rt)
replaces changed objects in a private directory. A fresh linker checks
native imports against the image Bazel built for the program.

## When to restart

Restart after changes to BUILD files, dependencies, toolchains, generated
sources or native imports. Also restart after changing only a trait
implemented for `str` or a slice, an [upstream limitation](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/REFERENCE.md#a-crate).
The launcher locks each output path while it runs. Only one `roundtrip`
session can be active in a checkout at a time.

Sessions run on the machine where you edit files and skip proofs. Regular
Bazel builds and tests use separate outputs. Run
`bazelisk test //tools/dev:incremental_test` to exercise a clean Tokei build,
a source error, an unavailable native import and recovery in a temporary
workspace.
