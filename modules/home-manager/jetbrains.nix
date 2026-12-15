{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.ms0503.jetbrains;
in
{
  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      clion
      intellij-idea
      jetbrains-gateway
      rider
      rust-rover
      webstorm
    ];
  };
  options.ms0503.jetbrains.enable = mkEnableOption "JetBrains IDEs";
}
