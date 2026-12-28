# AGENTS.md

## Accessing programs

If a command is not available in `$PATH`, then use `nix` to run
the program with either:

- `nix run nixpkgs#<package>`
- `nix shell nixpkgs#<package1> nixpkgs#<package2> ... --command <command>`

## Navigation

Do not use web search for project-specific questions — ask instead.

## Rules

### Do Not Delete

- `*.lock` files — always commit lockfile changes with dependency updates

### Requires Explicit Approval

- Adding new npm/Go/Python dependencies
- Changing test configuration
- Modifying database schema (use migrations instead)
