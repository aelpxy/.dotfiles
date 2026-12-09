function fish_should_add_to_history
    string match -qr '^\s' -- $argv; and return 1
    string match -qr '(?i)(token|secret|passw(or)?d|api_?key)\w*\s*=|--pass|authorization:|bearer\s|\bset\s+(-\w+\s+)*\w*(token|secret|passw(or)?d|api_?key)' -- $argv
    and return 1
    return 0
end
