function rgf --description 'Search with ripgrep, pick a match in fzf and open it at that line'
    if test (count $argv) -eq 0
        echo "usage: rgf <pattern> [rg args]"
        return 1
    end

    set -l picked (rg --line-number --no-heading --color=always --smart-case $argv | fzf --ansi --reverse \
        --delimiter : --prompt 'rg › ' \
        --with-shell 'fish -c' \
        --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
        --preview-window 'right,60%,+{2}+3/3')
    or return

    set -l parts (string split -m2 : -- $picked)
    $EDITOR +$parts[2] $parts[1]
end
