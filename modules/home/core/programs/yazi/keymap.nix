{ ... }:

{
  programs.yazi.keymap = {
    mgr.prepend_keymap = [
      {
        on = [ "q" ];
        run = "noop";
      }
      {
        on = [ "~" ];
        run = "noop";
      }
      {
        on = [ "?" ];
        run = "help";
        desc = "Open help";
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
        on = [
          "o"
        ];
        run = "plugin smart-enter";
        desc = "Enter directory, or open the file";
      }
      {
        on = [
          "<Enter>"
        ];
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
        on = [
          "f"
        ];
        run = "plugin jump-to-char";
        desc = "Jump to char";
      }
    ];
  };
}
