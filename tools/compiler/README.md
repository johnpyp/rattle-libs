# Rattle compiler for Linux x86-64

From the [repository root](../../README.md#build), run

```sh
tools/bootstrap.sh
bazelisk run //examples/formats
```

[Bootstrap](../bootstrap.sh) downloads the [compiler release](https://github.com/johnpyp/rattle-libs/releases/tag/compiler-3237c149)
and a shallow checkout of [Rattle 3237c149](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56).
Bazel reads its rules, standard library and logic from the checkout. The
archive contains the compiler and its [notices](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/bootstrap/notices.md).
No proof results are included. The compiler is a trusted executable in
the [upstream bootstrap model](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/bootstrap/README.md).

## Choose a compiler

| Command | Source |
| --- | --- |
| `tools/bootstrap.sh` | Check the archive before unpacking and the executable before linking it at `.rattle` |
| `RATTLE_HOME=/path/to/rattle tools/bootstrap.sh` | Use your own built checkout of the pinned revision |
| `tools/bootstrap.sh --from-source` | Run the upstream bootstrap with rustup in a separate cache |

Managed checkouts live under `${XDG_CACHE_HOME:-$HOME/.cache}/rattle`.
Repeat runs reuse them. A private release requires the GitHub CLI signed
in to an account with read access. Public downloads work with curl alone.
If a download or hash check fails, the script stops before switching
`.rattle`. An exported example uses the same installer and cache.

## Check the release

The executable was built from the pinned checkout with the upstream
[bootstrap script](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/bootstrap.sh)
and its pinned nightly toolchain. Check the hashes against the two values
in [tools/bootstrap.sh](../bootstrap.sh).

```sh
sha256sum rattle-linux-x86_64.tar.xz
tar -xJOf rattle-linux-x86_64.tar.xz rattle | sha256sum
```

## Prepare a release

Use a fresh [source build](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#building-from-source).
Generate notices in that same upstream checkout. This revision of the
notice collector discards the lockfile while looking up each crate.
Keep AnTT's lockfile for those lookups so Cargo can retrieve the pinned
[`serde_core` 1.0.229](https://github.com/serde-rs/serde/issues/3088#issuecomment-7533912106).
The temporary script changes only notice collection.

```sh
checkout=/path/to/upstream-rattle
(
  set -eu
  cd "$checkout/rattle"
  script=$(mktemp bootstrap/.notices.XXXXXXXX)
  trap 'rm -f "$script"' EXIT
  sed '/^  manifest=$(cargo metadata/i\  install -m 644 Cargo.lock "$work/fetch/Cargo.lock"' \
    bootstrap/notices.sh > "$script"
  bash "$script"
)
tools/compiler/package.sh "$checkout"
```

[package.sh](package.sh) creates a deterministic tarball from the executable,
generated notices and upstream attribution. It prints both SHA-256 digests.
Update the revision and hashes in the installer and publish the tarball on
a new release tag. Keep older assets available for pinned checkouts.
