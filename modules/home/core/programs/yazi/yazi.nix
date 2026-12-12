{
  config,
  lib,
  icon,
  ...
}:

let
  desktop = config.homeDesktop;
  theme = config.homeCore.themeConfig;
in
{
  programs.yazi = {
    enable = true;
    enableFishIntegration = config.programs.fish.enable;
    enableZshIntegration = config.programs.zsh.enable;
    theme = {
      app.overall = lib.mkIf (!desktop.enable) {
        bg = theme.tokens.bg;
      };
      indicator.padding = {
        open = icon.block_open;
        close = icon.block_close;
      };
    };
  };
}
