function __@name@_at
    set -l scope '@name@'
    set -l words (commandline -opc)
    set -l pending 0
    set -l pos 0
    set -l literal 0
    for word in $words[2..-1]
        set -l previous $pending
        set pending 0
        if test "$previous" = 1
            continue
        end
        if test $literal = 1
            set pos (math $pos + 1)
            continue
        end
        if string match -rq -- '^-[a-zA-Z].' "$word"
            switch "$scope"
@switches@            end
        end
        switch "$scope:$word"
@transitions@            case '*:--'
                set literal 1
            case '*:-*'
            case '*'
                if test "$previous" = 0
                    set pos (math $pos + 1)
                end
        end
    end
    test "$scope" = "$argv[1]"; or return 1
    if test (count $argv) -gt 1
        if test "$argv[2]" = value
            contains -- "$pending" $argv[3..-1]
            return $status
        end
        test $pending = 0; or return 1
        if test (count $argv) -gt 2
            test $pos -ge "$argv[2]"
        else
            test $pos -eq "$argv[2]"
        end
    end
end

complete -c @name@ -f
@options@
