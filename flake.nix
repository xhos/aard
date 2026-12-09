{
  description = "aard, a quickshell desktop shell";

  inputs.nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    forEachSystem = nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-linux"];
  in {
    homeManagerModules.default = import ./nix/module.nix self;

    devShells = forEachSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShell {
        packages = [pkgs.quickshell pkgs.kdePackages.qtdeclarative];
        shellHook = ''
          alias run='qs -p .'
        '';
      };
    });
  };
}
