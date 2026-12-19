#!/usr/bin/env bash
# Package an already bootstrapped upstream checkout and its generated notices.
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 /path/to/rattle-checkout" >&2; exit 2; }
root=$(realpath "$1")
build=$root/rattle/build
[[ -x $build/rattle && -s $build/notices/README.md ]] || {
    echo "Run bootstrap.sh and bootstrap/notices.sh in $root/rattle first." >&2
    exit 1
}

export LC_ALL=C
unset TAR_OPTIONS XZ_DEFAULTS XZ_OPT
out=rattle-linux-x86_64.tar.xz
tmp=$(mktemp -d ./.package.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
cp "$build/rattle" "$tmp/rattle"
cp -R "$build/notices" "$tmp/notices"
cp "$root"/{LICENSE,NOTICE} "$tmp/notices/"
install -Dm644 "$root/antt/mathlib/NOTICE.md" "$tmp/notices/antt/mathlib/NOTICE.md"

tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner \
    --mode=u=rwX,go=rX,a-st -cf - -C "$tmp" rattle notices |
    xz -6 --threads=1 --check=crc64 > "$tmp/$out"
mv -T "$tmp/$out" "$out"
sha256sum "$build/rattle" "$out"
