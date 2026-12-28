{
  description = "home-manager.news: Get news of home-manager module changes as a RSS/Atom feed";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      flake.news =
        let
          home = inputs.home-manager.lib.homeManagerConfiguration {
            pkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
            modules = [
              {
                home.username = "news";
                home.homeDirectory = "/home/news";
                home.stateVersion = "26.11";
              }
            ];
          };
        in
        {
          inherit (home.config.news) display entries;
        };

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
              actionlint
              bash-language-server
              check-jsonschema
              committed
              deadnix
              editorconfig-checker
              gh
              gh-actions-lock
              gnumake
              home-manager
              just
              just-lsp
              keep-sorted
              lychee
              mbake
              modd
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
              vscode-json-languageserver
              wrkflw
              yaml-language-server
              zizmor
              # keep-sorted end
            ];
          };

          formatter = pkgs.nixfmt;
        };
    };
}
