set unstable
set lists
set script-interpreter := ["nu", "--no-config-file", "--no-history", "-c"]

[default]
[private]
list-tasks:
    @just --list --list-submodules
