{
  description = "home-manager.news: Get news of home-manager module changes as a RSS/Atom feed";

  inputs = {
    # keep-sorted start block=yes
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # keep-sorted end
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        {
          # https://flake.parts/overlays#consuming-an-overlay
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [ ];
            config = { };
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              # keep-sorted start block=yes
              bash-language-server
              committed
              deadnix
              editorconfig-checker
              just
              just-lsp
              keep-sorted
              lychee
              nil
              nixfmt
              nu-lint
              nufmt
              nushell
              prek
              rumdl
              shellcheck
              shfmt
              statix
              tagref
              tombi
              typos
              # keep-sorted end
            ];
          };

          formatter = pkgs.nixfmt;
        };
    };
}
