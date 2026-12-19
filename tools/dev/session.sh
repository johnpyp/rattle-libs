#!/usr/bin/env bash
set -euo pipefail
runfiles=$PWD
name=@NAME@
image="@IMAGE@"
cd "${BUILD_WORKSPACE_DIRECTORY:?Start the session with bazelisk run}"
usage() {
    echo "Usage: bazelisk run <dev target> -- [--watch|--incremental|--once]" >&2
    exit 2
}
(( $# <= 1 )) || usage
case ${1:---watch} in
    --watch) mode=--watch ;;
    --incremental) mode=--incremental ;;
    --once) mode=--incremental; exec </dev/null ;;
    *) usage ;;
esac

umask 077
mkdir -p .local
exec 9>".local/$name.lock"
flock -n 9 || { echo "Another compiler is building $name. Stop it first." >&2; exit 1; }
if [[ -n $image ]]; then
    RATTLE_DEV_CACHE=$(mktemp -d .local/tmp.XXXXXXXX)
    trap 'rm -rf "$RATTLE_DEV_CACHE"' EXIT
    export RATTLE_DEV_CACHE
    export RATTLE_DEV_IMAGE="$runfiles/$image"
    export RATTLE_DEV_LINKER="$runfiles/@LINKER@"
fi

crates=(
    @CRATES@
)
echo "Building .local/$name without proofs. Run bazelisk test //... to run the test suite." >&2
"$runfiles/@DRIVER@" build --unproved "$mode" --threads 2 \
    --crate-name "$name" --output ".local/$name" --library-crates @LIBRARIES@ "${crates[@]}"
