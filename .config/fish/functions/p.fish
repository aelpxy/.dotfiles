function p --description 'Jump to a project in ~/Documents/Workspace'
    set -l root ~/Documents/Workspace
    set -l dir (fd --type d --min-depth 2 --max-depth 2 --hidden --exclude .git --exclude node_modules . $root \
        | string replace $root/ '' | string trim -r -c / \
        | fzf --reverse --prompt 'project › ' --query "$argv")
    or return
    cd $root/$dir
end
