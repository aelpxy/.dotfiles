function killport --description "Kill whatever is bound to a port"
    if test (count $argv) -eq 0
        echo "usage: killport <port>"
        return 1
    end

    set -l pids (lsof -t -i:$argv[1])
    if test -z "$pids"
        echo "nothing listening on port $argv[1]"
        return 1
    end

    kill $pids
    sleep 1
    for p in $pids
        if kill -0 $p 2>/dev/null
            kill -9 $p
            echo "force killed $p"
        end
    end
end
