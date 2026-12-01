{ config, ... }:

let
  core = config.homeCore;
in
{
  programs.herdr = {
    enable = core.multiplexer == "herdr";
    enableClaudeIntegration = true;
    enableCodexIntegration = true;
    enableOpencodeIntegration = true;
    settings = {
      onboarding = false;
      keys = {
        prefix = "ctrl+space";
        toggle_sidebar = "prefix+e";
        edit_scrollback = "prefix+shift+e";
        goto = "prefix+space";

        workspace_picker = "";
        next_workspace = "prefix+]";
        previous_workspace = "prefix+[";

        new_workspace = "prefix+a";
        close_workspace = "prefix+shift+a";

        new_tab = "prefix+w";
        close_tab = "prefix+shift+w";

        split_vertical = "prefix+v";
        split_horizontal = "prefix+shift+v";
        close_pane = "prefix+x";

        focus_pane_left = "prefix+h";
        focus_pane_down = "prefix+j";
        focus_pane_up = "prefix+k";
        focus_pane_right = "prefix+l";

        swap_pane_left = "prefix+shift+h";
        swap_pane_down = "prefix+shift+j";
        swap_pane_up = "prefix+shift+k";
        swap_pane_right = "prefix+shift+l";

        previous_tab = "prefix+shift+n";
        next_tab = "prefix+n";
        rename_tab = "prefix+comma";
        rename_workspace = "prefix+shift+comma";

        copy_mode = "prefix+enter";
        help = "prefix+?";
      };

      ui = {
        mouse_capture = true;
      };
    };
  };
}
