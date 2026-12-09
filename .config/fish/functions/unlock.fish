function unlock --description "Cache GPG signing key and SSH key passphrases"
    set -l key (git config --global --includes user.signingkey)
    if test -n "$key"
        echo unlock | gpg --clearsign -u $key >/dev/null; and echo "gpg unlocked"
    end
    set -l loaded (ssh-add -l 2>/dev/null | string split -f2 ' ')
    set -l keys
    for pub in ~/.ssh/*.pub
        set -l priv (string replace -r '\.pub$' '' -- $pub)
        test -f $priv; or continue
        contains -- (ssh-keygen -lf $pub | string split -f2 ' ') $loaded; or set -a keys $priv
    end
    if test -n "$keys"
        ssh-add $keys
    else
        echo "ssh already unlocked"
    end
end
