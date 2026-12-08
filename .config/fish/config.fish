# ~/.config/fish/config.fish

# ---------- Environment (all shells) ----------
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
end

set -gx EDITOR nano
set -gx VISUAL nano

set -gx FZF_DEFAULT_OPTS "\
--color=fg:#cccccc,bg:-1,hl:#3994bc \
--color=fg+:#ffffff,bg+:#1f323b,hl+:#29b8db,gutter:-1 \
--color=info:#3994bc,prompt:#3994bc,pointer:#3994bc,marker:#23d18b \
--color=spinner:#29b8db,header:#666666,border:#2a2b2c,query:#cccccc"
set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --follow --exclude .git"

set -gx GOPATH $HOME/.go
if test (uname) = Darwin
    set -gx PNPM_HOME "$HOME/Library/pnpm"
else
    set -gx PNPM_HOME "$HOME/.local/share/pnpm"
end
set -gx BUN_INSTALL "$HOME/.bun"

fish_add_path $HOME/.local/bin
fish_add_path $GOPATH/bin
fish_add_path $HOME/.cargo/bin
fish_add_path $PNPM_HOME
fish_add_path $PNPM_HOME/bin
fish_add_path $BUN_INSTALL/bin
fish_add_path $HOME/.opencode/bin
fish_add_path /opt/homebrew/opt/node@26/bin

# ---------- Interactive only ----------
if status is-interactive
    set -g fish_greeting
    set -gx GPG_TTY (tty)

    # Navigation
    alias ...="cd ../.."
    alias ....="cd ../../.."
    alias .....="cd ../../../.."
    alias work="cd ~/Documents/Workspace"

    # Listing
    alias ls='lsd -al --color=auto'
    alias la='lsd -a --color=auto'
    alias ll='lsd -l --color=auto'
    alias tree='lsd --tree --depth 2 --color=auto'
    alias cat='bat --paging=never --style=changes,header,grid,snip'

    # Misc
    alias reload="exec fish"

    function starship_transient_prompt_func
        starship module character
    end
    starship init fish | source
    enable_transience
    zoxide init fish --cmd cd | source
    fzf --fish | source
end

if test -S "$XDG_RUNTIME_DIR/ssh-agent.socket"
    set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket
end
