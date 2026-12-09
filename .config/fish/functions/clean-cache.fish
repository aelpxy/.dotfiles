function clean-cache --description 'Empty trash, old /tmp files, Workspace node_modules, pnpm, go and cargo caches. --system also cleans dnf, journal and flatpak'
    argparse s/system -- $argv
    or return

    set -l before (df -Pk $HOME | tail -1 | string split -n ' ')[4]

    rm -f ~/.xsession-errors ~/.xsession-errors.old ~/.wget-hsts
    find $HOME/.local/share/Trash/files $HOME/.local/share/Trash/info -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null
    find /tmp /var/tmp -mindepth 1 -maxdepth 1 -user $USER -mtime +1 -exec rm -rf {} + 2>/dev/null
    find $HOME/Documents/Workspace -name node_modules -type d -prune -exec rm -rf {} + 2>/dev/null

    command -q pnpm; and pnpm store prune >/dev/null
    command -q go; and go clean -cache -modcache
    if test (uname) = Darwin; and command -q brew
        brew autoremove
        brew cleanup --prune=all -s
        rm -rf (brew --cache)
    end
    rm -rf $HOME/.cargo/registry/cache $HOME/.cargo/registry/src $HOME/.cargo/git/checkouts

    if set -q _flag_system
        sudo dnf clean all -q
        sudo journalctl --vacuum-time=2weeks -q
        flatpak uninstall --unused -y --noninteractive >/dev/null
    end

    set -l after (df -Pk $HOME | tail -1 | string split -n ' ')[4]
    set -l kb (math "max(0, $after - $before)")
    if test $kb -ge 1048576
        echo "freed "(math -s1 $kb / 1048576)"G"
    else if test $kb -ge 1024
        echo "freed "(math -s1 $kb / 1024)"M"
    else
        echo "freed "$kb"K"
    end
end
