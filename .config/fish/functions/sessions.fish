function sessions --description 'Pick Claude and Codex sessions in fzf and delete them'
    if test "$argv[1]" = --preview
        __sessions_preview $argv[2]
        return
    end

    set -l lines (__sessions_list)
    if test (count $lines) -eq 0
        echo "no sessions found"
        return
    end

    set -l picked (printf '%s\n' $lines | fzf --multi --ansi --reverse \
        --delimiter \t --with-nth 2 \
        --border rounded --info inline-right \
        --prompt 'sessions › ' \
        --header 'tab select · ctrl-a all · enter delete · esc quit' \
        --bind 'ctrl-a:select-all' \
        --with-shell 'fish -c' \
        --preview 'sessions --preview {1}' \
        --preview-window 'right,55%,wrap')
    or return

    set -l targets (string split -f1 \t -- $picked)
    echo
    printf '  %s\n' (string replace $HOME '~' -- $targets)
    echo
    read -l -P "delete "(count $targets)" session(s)? [y/N] " answer
    test "$answer" = y; or return

    for f in $targets
        rm -f -- $f
        if string match -q "$HOME/.claude/*" -- $f
            set -l id (path change-extension '' (path basename $f))
            rm -rf -- (path dirname $f)/$id $HOME/.claude/session-env/$id $HOME/.claude/file-history/$id
        end
    end
    echo "deleted "(count $targets)" session(s)"
end

function __sessions_list
    set -l files ~/.claude/projects/*/*.jsonl
    if test -d ~/.codex/sessions
        set -a files (find ~/.codex/sessions -name 'rollout-*.jsonl')
    end
    test (count $files) -eq 0; and return

    set -l claude_q 'first(inputs | select(.type == "user" and (.isMeta | not) and (.message.content | type) == "string" and (.message.content | startswith("<") | not))) | "\(.cwd)\t\(.message.content | gsub("\\\\s+"; " ") | ltrimstr(" "))"'
    set -l codex_q 'first(inputs | select(.type == "session_meta") | .payload.cwd) as $cwd | "\($cwd)\t\(first(inputs | select(.type == "event_msg" and .payload.type == "user_message") | .payload.message | gsub("\\\\s+"; " ") | ltrimstr(" ")) // "")"'

    for f in (ls -t -- $files)
        set -l tool claude
        set -l color yellow
        set -l q $claude_q
        if string match -q "$HOME/.codex/*" -- $f
            set tool codex
            set color cyan
            set q $codex_q
        end

        set -l meta (string split -m1 \t -- (jq -rn $q $f 2>/dev/null))
        set -l project -
        test -n "$meta[1]"; and set project (path basename $meta[1])
        set -l prompt (string shorten -m 100 -- "$meta[2]")

        printf '%s\t%s%-6s%s  %s%s%s  %-20s  %s\n' $f \
            (set_color $color) $tool (set_color normal) \
            (set_color brblack) (date -r $f '+%Y-%m-%d %H:%M') (set_color normal) \
            (string shorten -m 20 -- $project) $prompt
    end
end

function __sessions_preview
    set -l f $argv[1]
    set -l q 'select(.type == "user" and (.isMeta | not) and (.message.content | type) == "string" and (.message.content | startswith("<") | not)) | .message.content'
    string match -q "$HOME/.codex/*" -- $f
    and set q 'select(.type == "event_msg" and .payload.type == "user_message") | .payload.message'

    set_color --bold
    string replace $HOME '~' -- $f
    set_color normal
    set_color brblack
    echo (date -r $f '+%Y-%m-%d %H:%M')" · "(du -h $f | string split -f1 \t)
    set_color normal
    echo

    set -l fmt '| gsub("^\\\\s+|\\\\s+$"; "") | "\u001b[33m›\u001b[0m " + gsub("\n"; "\n  ") + "\n"'
    jq -r "$q $fmt" $f 2>/dev/null
end
