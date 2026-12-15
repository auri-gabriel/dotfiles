dlogs() {
    local rows selected
    rows=$(docker ps -a --format '{{.ID}} {{.Names}} {{.Status}}') || return
    [[ -n $rows ]] || { echo 'No containers found.' >&2; return 1; }
    selected=$(fzf --preview 'docker logs --tail 30 {1} 2>&1' <<< "$rows") || return
    docker logs --tail 200 "${selected%% *}"
}

gbr() {
    git for-each-ref --format='%(refname:short)' refs/heads refs/remotes |
        fzf --preview 'git log -20 --oneline {} --'
}

gcof() {
    local entry
    entry=$(git log --format='%h %s' | fzf --no-sort \
        --preview 'git show --color=always --stat {1}') || return
    git show "${entry%% *}"
}
