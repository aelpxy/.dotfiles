function clean-cache --description 'Empty trash, old /tmp files, Workspace node_modules, pnpm, go and cargo caches. --system also cleans dnf, journal and flatpak'
    argparse s/system -- $argv
    or return

    set -l before (df --output=avail -B1 $HOME | tail -1)

    rm -f ~/.xsession-errors ~/.xsession-errors.old ~/.wget-hsts
    find $HOME/.local/share/Trash/files $HOME/.local/share/Trash/info -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null
    find /tmp /var/tmp -mindepth 1 -maxdepth 1 -user $USER -mtime +1 -exec rm -rf {} + 2>/dev/null
    find $HOME/Documents/Workspace -name node_modules -type d -prune -exec rm -rf {} + 2>/dev/null

    command -q pnpm; and pnpm store prune >/dev/null
    command -q go; and go clean -cache -modcache
    command -q brew; and brew cleanup
    rm -rf $HOME/.cargo/registry/cache $HOME/.cargo/registry/src $HOME/.cargo/git/checkouts

    if set -q _flag_system
        sudo dnf clean all -q
        sudo journalctl --vacuum-time=2weeks -q
        flatpak uninstall --unused -y --noninteractive >/dev/null
    end

    set -l after (df --output=avail -B1 $HOME | tail -1)
    echo "freed "(numfmt --to=iec (math "max(0, $after - $before)"))
end
