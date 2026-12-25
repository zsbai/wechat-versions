{
  description = "Local development environment for wechat-versions";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      git-hooks,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      mkTreefmt =
        pkgs:
        pkgs.writeShellApplication {
          name = "treefmt";
          runtimeInputs = with pkgs; [
            treefmt
            ruff
            nixfmt
          ];
          text = ''exec ${pkgs.lib.getExe pkgs.treefmt} "$@"'';
        };
    in
    {
      formatter = forAllSystems mkTreefmt;

      checks = forAllSystems (pkgs: {
        pre-commit-check = git-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          src = ./.;
          hooks.treefmt = {
            enable = true;
            package = mkTreefmt pkgs;
          };
        };
      });

      devShells = forAllSystems (
        pkgs:
        let
          pre-commit = self.checks.${pkgs.stdenv.hostPlatform.system}.pre-commit-check;
        in
        {
          default = pkgs.mkShellNoCC {
            packages =
              with pkgs;
              [
                python3
                ruff
                nixfmt
                _7zz
                wget
                gh
                actionlint
                shellcheck
              ]
              ++ pre-commit.enabledPackages;

            shellHook = ''
              ${pre-commit.shellHook}
              echo "wechat-versions devShell ready (python3, ruff, nixfmt, treefmt, 7zz, wget, gh, actionlint, shellcheck)"
            '';
          };
        }
      );
    };
}
