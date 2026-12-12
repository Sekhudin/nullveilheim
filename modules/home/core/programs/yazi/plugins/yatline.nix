{
  config,
  lib,
  icon,
  pkgs,
  ...
}:

let
  desktop = config.homeDesktop;
  theme = config.homeCore.themeConfig;
in
{
  programs.yazi.plugins.yatline = {
    package = pkgs.yaziPlugins.yatline;
    setup = true;
    settings = {
      display_header_line = false;
      display_status_line = true;
      component_positions = [
        "status"
        "tab"
      ];
      padding = {
        inner = 1;
        outer = 1;
      };
      section_separator = {
        open = icon.circle_left;
        close = icon.circle_right;
      };
      part_separator = {
        open = icon.resource;
        close = icon.resource;
      };
      style_c = lib.mkIf (!desktop.enable) {
        fg = theme.tokens.fg;
        bg = theme.tokens.bg;
      };
    };
  };
}
