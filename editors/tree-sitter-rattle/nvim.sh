#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

action=${1:-test}
data=$(nvim -u NONE -n -i NONE --headless '+lua io.write(vim.fn.stdpath("data"))' +qa)
stage=$PWD/.build/site
files=(
    parser/rattle.so parser/antt.so
    queries/rattle/highlights.scm queries/rattle/injections.scm queries/antt/highlights.scm
    ftdetect/rattle.lua ftplugin/rattle.lua ftplugin/antt.lua
)

build() {
    local ts rattle revision antt
    ts=${TREE_SITTER:-$(command -v tree-sitter || echo "$data/mason/bin/tree-sitter")}
    if [[ ! -x $ts ]]; then
        echo "Install tree-sitter-cli 0.26.5 or set TREE_SITTER to its path." >&2
        exit 1
    fi
    ts=$(realpath "$ts")
    rattle=${RATTLE_HOME:-../../.rattle}
    revision=$(sed -n 's/^revision=//p' ../../tools/bootstrap.sh)
    if [[ $(git -C "$rattle" rev-parse HEAD 2>/dev/null) != "$revision" ]]; then
        echo "Set RATTLE_HOME to a checkout of anthropics/rattle at $revision." >&2
        exit 1
    fi

    npm ci --ignore-scripts --no-audit --no-fund
    mkdir -p "$stage"/{parser,queries/{rattle,antt}}
    "$ts" generate --abi 15
    "$ts" build -o "$stage/parser/rattle.so"
    "$ts" test
    cp queries/*.scm "$stage/queries/rattle/"
    cp -R nvim/{ftdetect,ftplugin} "$stage/"

    # The pinned grammar reads ../../tools/words/words.json. Preserve that
    # layout in a scratch copy so generation never writes to RATTLE_HOME.
    antt=.build/antt
    mkdir -p "$antt"/{editors,tools/words}
    cp -R "$rattle/antt/editors/tree-sitter" "$antt/editors/"
    cp "$rattle/antt/tools/words/words.json" "$antt/tools/words/"
    (
        cd "$antt/editors/tree-sitter"
        "$ts" generate --abi 15
        "$ts" build -o "$stage/parser/antt.so"
        "$ts" test
    )
    cat nvim/antt.scm "$antt/editors/tree-sitter/queries/highlights.scm" \
        > "$stage/queries/antt/highlights.scm"
}

verify() {
    nvim --headless -n -i NONE "$@" '+luafile test/nvim.lua' +qa
}

# Check the full set before changing anything. Each upgrade and removal must
# match the checksums recorded when these files were installed.
deploy() (
    local manifest="$data/tree-sitter-rattle.sha256" file
    local marker='# tree-sitter-rattle nvim.sh'
    if [[ -L $manifest || ( -e $manifest && $(head -n1 "$manifest") != "$marker" ) ]]; then
        echo "Unrecognized manifest: $manifest" >&2
        exit 1
    fi
    [[ $1 != uninstall || -f $manifest ]] || return 0
    mkdir -p "$data/site"
    cd "$data/site"
    for file in "${files[@]}"; do
        if [[ -L $file || -L ${file%/*} || -L ${file%%/*} ]] ||
            { [[ -e $file ]] && ! grep -Fqx -- "$(sha256sum "$file")" "$manifest" 2>/dev/null; }; then
            echo "Refusing to change an unrelated or edited file: $PWD/$file" >&2
            exit 1
        fi
    done
    if [[ $1 == install ]]; then
        for file in "${files[@]}"; do
            install -Dm644 "$stage/$file" "$file"
        done
        { echo "$marker"; sha256sum "${files[@]}"; } > "$manifest"
        echo "Installed in $PWD"
    else
        rm -f -- "${files[@]}" "$manifest"
        rmdir queries/rattle queries/antt 2>/dev/null || true
        echo "Removed from $PWD"
    fi
)

case $action in
    test|install)
        build
        verify --clean --cmd 'set runtimepath^=./.build/site'
        if [[ $action == install ]]; then
            deploy install
            verify
        fi
        ;;
    verify) verify ;;
    uninstall) deploy uninstall ;;
    *) echo "Usage: $0 test|install|verify|uninstall" >&2; exit 2 ;;
esac
