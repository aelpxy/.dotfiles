function lock --description "Forget cached GPG and SSH key passphrases"
    gpgconf --reload gpg-agent; and echo "gpg locked"
    ssh-add -D
end
