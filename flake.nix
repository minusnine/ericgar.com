{
  description = "Development and deployment environment for ericgar.com";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import nixpkgs { inherit system; };
          }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs }:
        let
          # Compatibility wrapper for scripts/image.sh which invokes avconv
          avconv = pkgs.writeShellScriptBin "avconv" ''
            exec ${pkgs.ffmpeg}/bin/ffmpeg "$@"
          '';
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              # Site build & Firebase deployment
              firebase-tools
              gnumake
              hugo

              # Media processing (scripts/image.sh)
              avconv
              ffmpeg
              imagemagick

              # Go tooling (scripts/image.go)
              go
              gopls
              gotools

              # VCS & workflow tools
              actionlint
              gh
              git
              git-lfs
              jujutsu
            ];
          };
        }
      );
    };
}
