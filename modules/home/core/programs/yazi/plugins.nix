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
  programs.yazi.plugins = {
    chmod = {
      package = pkgs.yaziPlugins.chmod;
    };
    full-border = {
      package = pkgs.yaziPlugins.full-border;
      settings = {
        set = "plain";
      };
    };
    jump-to-char = {
      package = pkgs.yaziPlugins.jump-to-char;
    };
    mount = {
      package = pkgs.yaziPlugins.mount;
    };
    smart-enter = {
      package = pkgs.yaziPlugins.smart-enter;
    };
    yatline = {
      package = pkgs.yaziPlugins.yatline;
      setup = true;
      settings = {
        padding = {
          inner = 1;
          outer = 1;
        };
        display_header_line = false;
        display_status_line = true;
        component_positions = [
          "status"
          "tab"
        ];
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
  };
}
