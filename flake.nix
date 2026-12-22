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

    packages = forEachSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      calendar = pkgs.writers.writePython3Bin "aard-calendar" {
        libraries = ps: [ps.icalendar ps.recurring-ical-events];
      } ./scripts/calendar.py;
    });

    devShells = forEachSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShell {
        packages = [pkgs.quickshell pkgs.kdePackages.qtdeclarative pkgs.kdePackages.qtshadertools];
        shellHook = ''
          alias run='qs -p .'
          alias shaders='for f in shaders/*.frag; do qsb --qt6 -o $f.qsb $f; done'
        '';
      };
    });
  };
}
