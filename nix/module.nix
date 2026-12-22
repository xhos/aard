self: {
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.programs.aard;
in {
  options.programs.aard = {
    enable = lib.mkEnableOption "aard quickshell";
    source = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/me/Projects/aard";
      description = "Link a local checkout instead of the flake source, so edits hot-reload without a rebuild.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.quickshell self.packages.${pkgs.stdenv.hostPlatform.system}.calendar];

    xdg.configFile."quickshell/aard".source =
      if cfg.source != null
      then config.lib.file.mkOutOfStoreSymlink cfg.source
      else self.outPath;

    systemd.user.services.aard = {
      Unit = {
        Description = "aard quickshell";
        PartOf = ["graphical-session.target"];
        After = ["graphical-session.target"];
      };
      Service = {
        ExecStart = "${pkgs.quickshell}/bin/qs -c aard";
        Restart = "on-failure";
      };
      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
