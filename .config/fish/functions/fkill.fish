function fkill --description 'Pick processes in fzf and kill them, extra args go to kill'
    set -l pids (ps -eo pid,user,%cpu,%mem,command \
        | fzf --multi --reverse --header-lines 1 --prompt 'kill › ' \
        | string replace -r '^\s*(\d+).*' '$1')
    or return
    kill $argv $pids
end
