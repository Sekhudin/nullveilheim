{ pkgs, ... }:

{
  programs.yazi.plugins.full-border = {
    package = pkgs.yaziPlugins.full-border;
    settings = {
      set = "plain";
    };
  };
}
