{
  description = "home-manager.news: Get news of home-manager module changes as a RSS/Atom feed";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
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
            overlays = [
              inputs.roc-overlay.overlays.default
              (final: _prev: {
                inherit (inputs.home-manager.packages.${final.stdenv.hostPlatform.system}) home-manager;
              })
            ];
            config = { };
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              # keep-sorted start block=yes
              bash-language-server
              committed
              deadnix
              editorconfig-checker
              home-manager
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
              roc
              rumdl
              shellcheck
              shfmt
              statix
              tack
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
