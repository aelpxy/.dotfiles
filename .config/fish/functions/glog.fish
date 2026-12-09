function glog --description 'Browse git log in fzf, enter shows the commit, ctrl-y copies the hash'
    git rev-parse --git-dir >/dev/null 2>&1
    or begin
        echo "not a git repo"
        return 1
    end

    set -l copy wl-copy
    test (uname) = Darwin; and set copy pbcopy

    git log --color=always --format='%C(yellow)%h%C(reset) %C(brightblack)%ad%C(reset) %s %C(blue)%an%C(reset)%C(auto)%d' --date=short $argv \
        | fzf --ansi --reverse --no-sort --prompt 'log › ' \
            --header 'enter show · ctrl-y copy hash · esc quit' \
            --with-shell 'fish -c' \
            --preview 'git show --color=always --stat --patch {1}' \
            --preview-window 'right,60%' \
            --bind 'enter:execute(git show {1})' \
            --bind "ctrl-y:execute-silent(printf %s {1} | $copy)+abort"
end
