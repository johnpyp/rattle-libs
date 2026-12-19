#!/usr/bin/env bash
# Shared by this repository and the example in each library export.
set -euo pipefail
revision=3237c1496bb7566637d2bacf51c67d8c984d4e56
repository=johnpyp/rattle-libs
tag=compiler-${revision:0:8}
asset=rattle-linux-x86_64.tar.xz
archive_sha256=1530009e2b1aedf848b257ad79aebaa88eeebcb5f8c45cc9732fcc87d09549ea
compiler_sha256=f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0

fail() { echo "bootstrap: $*" >&2; exit 1; }

# A public release needs no GitHub account. For private releases, let the
# GitHub CLI handle authentication without passing credentials to curl.
download() {
    local url="https://github.com/$repository/releases/download/$tag/$asset"
    if command -v curl >/dev/null && curl -qfsL --connect-timeout 15 --proto '=https' "$url" -o "$1"; then
        return
    fi
    if command -v gh >/dev/null && gh release download "$tag" --repo "github.com/$repository" \
        --pattern "$asset" --output - >"$1"; then
        return
    fi
    fail "Cannot fetch $url. Check your connection and gh access, or use --from-source."
}

verify() {
    printf '%s  %s\n' "$1" "$2" | sha256sum --check --status ||
        fail "SHA-256 mismatch for $2"
}

case "${1:-}" in
    '') mode=release ;;
    --from-source) mode=source ;;
    -h|--help)
        echo 'Usage: tools/bootstrap.sh [--from-source]'
        echo 'Use the pinned Linux x86-64 release, or set RATTLE_HOME to an existing build.'
        echo 'Use --from-source for a separate, cached build from upstream sources.'
        exit 0 ;;
    *) fail "Unknown option $1. Run tools/bootstrap.sh --help." ;;
esac
(( $# <= 1 )) || fail "Run tools/bootstrap.sh --help for usage."
[[ $(uname -sm) == 'Linux x86_64' ]] || fail "Rattle requires x86-64 Linux."
if [[ -r /proc/cpuinfo ]] && ! grep -qw avx2 /proc/cpuinfo; then
    fail "Rattle requires AVX2."
fi

cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/rattle
if [[ $mode == source ]]; then
    root=$cache/source/$revision
elif [[ -n ${RATTLE_HOME:-} ]]; then
    root=$RATTLE_HOME
    mode=custom
else
    root=$cache/$revision
fi
root=$(realpath -m "$root")
cd "$(dirname "$0")/.."
[[ ! -e .rattle || -L .rattle ]] || fail ".rattle is occupied by a file or directory."

build=$root/rattle/build
if [[ $mode != custom && ! -x $build/rattle ]]; then
    parent=$(dirname "$root")
    mkdir -p "$parent"
    exec 9>"$root.lock"
    flock 9
    work=$(mktemp -d "$parent/.bootstrap.XXXXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    if [[ ! -d $root ]]; then
        git init --quiet "$work/repo"
        git -C "$work/repo" remote add origin https://github.com/anthropics/rattle.git
        git -C "$work/repo" fetch --quiet --no-tags --depth=1 origin "$revision"
        git -C "$work/repo" checkout --quiet --detach "$revision"
        mv -T "$work/repo" "$root"
    fi
fi

[[ $(git -C "$root" rev-parse HEAD) == "$revision" ]] ||
    fail "Expected a Rattle checkout at $revision."

if [[ -x $build/rattle ]]; then
    if [[ $mode == release ]]; then
        verify "$compiler_sha256" "$build/rattle"
    fi
else
    case "$mode" in
        custom) fail "RATTLE_HOME must contain an executable rattle/build/rattle." ;;
        source)
            (cd "$root/antt" && rustup target add x86_64-unknown-linux-musl)
            (cd "$root/rattle" && ./bootstrap.sh)
            ;;
        release)
            echo "Fetching $tag for Linux x86-64…" >&2
            download "$work/$asset"
            verify "$archive_sha256" "$work/$asset"
            tar -xJf "$work/$asset" -C "$work"
            verify "$compiler_sha256" "$work/rattle"
            mkdir -p "$build"
            cp -R "$work/notices" "$build/"
            mv -T "$work/rattle" "$build/rattle"
            ;;
    esac
fi
ln -sfnT "$root" .rattle
echo "Rattle ${revision:0:8} ready ($mode)."
