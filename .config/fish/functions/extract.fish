function extract --description 'Unpack archives by their extension'
    if test (count $argv) -eq 0
        echo "usage: extract <file>..."
        return 1
    end

    for f in $argv
        switch $f
            case '*.tar' '*.tar.*' '*.tgz' '*.tbz2' '*.txz' '*.tzst'
                tar -xf $f
            case '*.zip'
                unzip $f
            case '*.7z'
                7z x $f
            case '*.gz'
                gunzip -k $f
            case '*.bz2'
                bunzip2 -k $f
            case '*.xz'
                unxz -k $f
            case '*.zst'
                unzstd $f
            case '*'
                echo "extract: unknown archive $f"
                return 1
        end
        or return
    end
end
