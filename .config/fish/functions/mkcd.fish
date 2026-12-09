function mkcd --description 'Make a directory and cd into it'
    if test (count $argv) -ne 1
        echo "usage: mkcd <dir>"
        return 1
    end
    mkdir -p -- $argv[1]; and cd $argv[1]
end
