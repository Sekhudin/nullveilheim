{
  pkgs,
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
    extraPackages = with pkgs; [
      exiftool
      unrar
    ];
    theme = {
      app = {
        overall = lib.mkIf (!desktop.enable) {
          bg = theme.tokens.bg;
        };
      };
      indicator = {
        padding = {
          open = icon.block_open;
          close = icon.block_close;
        };
      };
    };
    settings = {
      mgr = {
        mouse_events = [ ];
      };

      opener.extract-rar = [
        {
          run = "sh -c 'for f do unrar x -o+ -idq \"$f\" || 7zz x -aou -sccUTF-8 \"$f\"; done' sh %s";
          desc = "Extract RAR here";
        }
      ];

      open.prepend_rules = [
        {
          mime = "application/{rar,vnd.rar,x-rar,x-rar-compressed}";
          use = "extract-rar";
        }
        {
          url = "*.{rar,cbr}";
          use = "extract-rar";
        }
      ];
    };
    plugins = {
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
    keymap = {
      mgr = {
        prepend_keymap = [
          {
            on = [ "?" ];
            run = "help";
            desc = "Open help";
          }
          {
            on = [
              "q"
            ];
            run = "noop";
          }
          {
            on = [
              "~"
            ];
            run = "noop";
          }
          {
            on = [
              ":"
              "q"
            ];
            run = "quit";
            desc = "Quit";
          }
          {
            on = [ "o" ];
            run = "plugin smart-enter";
            desc = "Enter directory, or open the file";
          }
          {
            on = [ "<Enter>" ];
            run = "plugin smart-enter";
            desc = "Enter directory, or open the file";
          }
          {
            on = [
              "c"
              "m"
            ];
            run = "plugin chmod";
            desc = "Chmod on selected files";
          }
          {
            on = [
              "g"
              "m"
            ];
            run = "plugin mount";
            desc = "Go to mount media";
          }
          {
            on = [ "f" ];
            run = "plugin jump-to-char";
            desc = "Jump to char";
          }
        ];
      };
    };
  };
}
