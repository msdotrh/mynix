{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.programs.sidra;
in
{
  options.programs.sidra = {
    enable = lib.mkEnableOption "Sidra Apple Music desktop client";
    package = lib.mkOption {
      type = lib.types.package;
      default = inputs.sidra.packages.${pkgs.stdenv.hostPlatform.system}.sidra;
      description = "The Sidra package to install.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
  };
}
