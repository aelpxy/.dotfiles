function gco --description 'Switch git branch with fzf'
    git rev-parse --git-dir >/dev/null 2>&1
    or begin
        echo "not a git repo"
        return 1
    end

    set -l branch (git for-each-ref --sort=-committerdate --format='%(refname)' refs/heads refs/remotes \
        | string match -v -r '^refs/remotes/[^/]+/HEAD$' \
        | string replace -r '^refs/(heads|remotes)/' '' \
        | fzf --reverse --prompt 'branch › ' \
            --with-shell 'fish -c' \
            --preview 'git log --oneline --color=always -20 {}')
    or return

    set -l remote (string split -m1 / -- $branch)[1]
    if contains -- $remote (git remote)
        git switch (string split -m1 / -- $branch)[2]
    else
        git switch $branch
    end
end
