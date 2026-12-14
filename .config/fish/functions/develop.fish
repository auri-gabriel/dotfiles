function develop
    if test (count $argv) -lt 1
        echo "Usage: develop PROJECT [SESSION]"
        return 2
    end

    set -l project (realpath $argv[1] 2>/dev/null)
    if test $status -ne 0; or not test -d "$project"
        echo "develop: project directory not found: $argv[1]" >&2
        return 1
    end

    set -l session (string replace -a -r '[^A-Za-z0-9_-]' '-' (basename "$project"))
    if test (count $argv) -ge 2
        set session $argv[2]
    end

    tmux new-session -A -s "$session" -c "$project"
end
