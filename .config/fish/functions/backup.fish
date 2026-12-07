function backup --description "Timestamped copy of a file"
    if test (count $argv) -eq 0
        echo "usage: backup <file>"
        return 1
    end
    cp -r $argv[1] $argv[1].bak.(date +%Y%m%d_%H%M%S)
end
