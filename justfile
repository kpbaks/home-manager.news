set unstable
set lists
set script-interpreter := ["nu", "--no-config-file", "--no-history", "-c"]

[default]
[private]
list-tasks:
    @just --list --list-submodules

alias hmn := home-manager-news
alias hm-news := home-manager-news

home-manager-news:
    nix run --experimental-features 'nix-command flakes' 'github:nix-community/home-manager#home-manager' -- news
