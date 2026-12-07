function ports --description "List listening ports, or what's on a given port"
    if test (count $argv) -eq 0
        sudo lsof -i -P -n | grep LISTEN
    else
        sudo lsof -i :$argv[1] -P -n
    end
end
