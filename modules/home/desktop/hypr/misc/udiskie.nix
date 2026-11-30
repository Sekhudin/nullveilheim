{ config, lib, ... }:

let
  cfg = config.homeDesktop;
  enableGhostty = config.programs.ghostty.enable;
  enableYazi = config.programs.yazi.enable;
in
{
  services.udiskie = {
    enable = cfg.enable;
    automount = true;
    tray = "auto";
    notify = false;
    settings = {
      program_options = lib.mkIf (enableGhostty && enableYazi) {
        file_manager = "ghostty -e yazi";
      };
    };
  };
}
