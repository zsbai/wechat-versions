{
  description = "Local development environment for wechat-versions";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
            }
          )
        );
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            python3
            _7zz
            wget
            gh
            actionlint
            shellcheck
          ];

          shellHook = ''
            echo "wechat-versions devShell ready (python3, 7zz, wget, gh, actionlint, shellcheck)"
          '';
        };
      });
    };
}
