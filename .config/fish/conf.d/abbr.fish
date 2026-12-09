status is-interactive; or return

abbr -a cls clear

abbr -a gs git status
abbr -a gd git diff
abbr -a gl git log --oneline -20
abbr -a gp git push
abbr -a gc git commit -m

abbr -a dc docker compose
abbr -a dcu docker compose up -d
abbr -a dcl docker compose logs -f

abbr -a sc sudo systemctl
abbr -a scu systemctl --user
abbr -a jc journalctl -xeu

abbr -a dnfi sudo dnf install
abbr -a dnfu sudo dnf upgrade --refresh

function __abbr_last_command
    echo $history[1]
end
function __abbr_last_arg
    echo (string split ' ' -- $history[1])[-1]
end
abbr -a !! --position anywhere --function __abbr_last_command
abbr -a '!$' --position anywhere --function __abbr_last_arg
