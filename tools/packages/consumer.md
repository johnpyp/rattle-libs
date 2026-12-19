# Rattle libraries

```sh
cd example
tools/bootstrap.sh
bazelisk run //:app
```

Edit [src/main.rt](example/src/main.rt) and keep the labels you import in
[BUILD.bazel](example/BUILD.bazel). Add `@rattle_libs` before `//lib/...`
in the library guides. Their development targets, tests, and examples
live in the source checkout.

To install in another project, copy [rattle_libs/](rattle_libs/) anywhere.
Merge the [module settings](example/MODULE.bazel) and
[.bazelrc](example/.bazelrc) into your workspace. Set the `rattle_libs`
override to the copy's location and the `rattle` override to your compiler.
The consuming workspace chooses the compiler and Rust toolchain.

Use x86-64 Linux with AVX2, GCC, GNU coreutils, Bash, Git, `flock`, tar,
XZ and Bazelisk. [Bootstrap](example/tools/bootstrap.sh) fetches the pinned
sources and verifies the prebuilt compiler. Use curl for public downloads
or an authenticated GitHub CLI for private releases. The cache is shared
with the library checkout.

Set `RATTLE_HOME` to reuse an existing checkout containing
`rattle/build/rattle`. For a separate source build, use
`tools/bootstrap.sh --from-source` with rustup and about 32 GiB of RAM.

Build locally by default. To send build inputs to a trusted Linux executor,
set `RBE_EXECUTOR` to its URL and use
`bazelisk build --config=rbe --remote_executor="$RBE_EXECUTOR" //:app`.
This profile requires remote execution and links versioned shared libraries.
