#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
revision=3237c1496bb7566637d2bacf51c67d8c984d4e56
root=${RATTLE_HOME:-${XDG_CACHE_HOME:-"$HOME/.cache"}/rattle/$revision}
if [[ ! -d $root ]]; then
    git clone --no-checkout --filter=blob:none https://github.com/anthropics/rattle.git "$root"
    git -C "$root" checkout --detach "$revision"
fi
root=$(realpath "$root")
if [[ $(git -C "$root" rev-parse HEAD) != "$revision" ]]; then
    echo "Rattle revision mismatch. Set RATTLE_HOME to an upstream checkout of $revision." >&2
    exit 1
fi
if [[ -e .rattle && ! -L .rattle ]]; then
    echo "The .rattle path is occupied. Move it aside before linking the compiler." >&2
    exit 1
fi
ln -sfnT "$root" .rattle
if [[ ! -x $root/rattle/build/rattle ]]; then
    (cd "$root/antt" && rustup target add x86_64-unknown-linux-musl)
    (cd "$root/rattle" && ./bootstrap.sh)
fi
sha256sum "$root/rattle/build/rattle"
