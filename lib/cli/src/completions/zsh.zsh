#compdef @name@
_@name@() {
    local scope='@name@' at=2 first=2 context state line switches word
    local optional=0 previous
    # Leave a bare optional flag usable after Tab. Keep '=' support when
    # the user types it or moves on to completing a value.
    local optional_suffix='='
    if [[ $words[CURRENT] == --* && $words[CURRENT] != *=* ]]; then optional_suffix=; fi
    local -a commands
    local -A opt_args
    while ((at < CURRENT)); do
        word="$words[at]"
        previous=$optional
        optional=0
        case "$scope" in
@switches@            *) switches= ;;
        esac
        while [[ $word == -??* && $switches == *"$word[2]"* ]]; do
            word="-${word[3,-1]}"
        done
        case "$scope:$word" in
@transitions@            *:--) break ;;
            *:-*) ;;
            *) ((previous)) || break ;;
        esac
        ((at+=1))
    done
    if ((first > 2)); then
        words=("$words[1]" "${(@)words[first,-1]}")
        ((CURRENT-=first-2))
    fi
    case "$scope" in
@options@    esac
}

if [[ "$funcstack[1]" == '_@name@' ]]; then
    _@name@ "$@"
else
    compdef _@name@ @name@
fi
