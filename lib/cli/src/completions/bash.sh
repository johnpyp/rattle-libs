_@name@() {
    local scope='@name@' cur="${COMP_WORDS[COMP_CWORD]}" i word pending= prefix=
    local literal=0 pos=0 files= slot switches optional=0 previous
    local -a values=()
    COMPREPLY=()
    for ((i=1; i<COMP_CWORD; i++)); do
        word="${COMP_WORDS[i]}"
        previous=$optional
        optional=0
        if [[ $pending ]]; then
            if [[ $word == = ]]; then continue; fi
            pending=
            if ((!previous)); then continue; fi
        fi
        if ((literal)); then ((pos+=1)); continue; fi
        case "$scope" in
@switches@            *) switches= ;;
        esac
        while [[ $word == -??* && $switches == *"${word:1:1}"* ]]; do
            word="-${word:2}"
        done
        case "$scope:$word" in
@transitions@            *:--) literal=1 ;;
            *:-*) ;;
            *) if ((!previous)); then ((pos+=1)); fi ;;
        esac
    done
    if [[ $pending && $cur == = ]]; then cur=; optional=0; fi
    if ((optional)) && [[ $cur == -?* && $cur != -[0-9]* ]]; then pending=; fi
    if ((!literal)) && [[ ! $pending && $cur == --*=* ]]; then
        optional=0
        pending="${cur%%=*}"
        prefix="$pending="
        cur="${cur#*=}"
    fi
    slot="${pending:-$pos}"
    if ((!literal)) && [[ ! $pending && $cur == -* ]]; then slot=; fi
    case "$scope:$slot" in
@slots@    esac
    if ((!literal)) && [[ ! $pending || $optional == 1 ]]; then
        case "$scope" in
@options@        esac
    fi
    for word in "${values[@]}"; do
        [[ $word == "$cur"* ]] && COMPREPLY+=("$prefix$word")
    done
    if [[ $files ]]; then
        compopt -o filenames 2>/dev/null || :
        while IFS= read -r word; do COMPREPLY+=("$prefix$word"); done < <(compgen "-$files" -- "$cur")
    fi
    return 0
}
complete -F _@name@ @name@
