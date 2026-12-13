{ config, ... }:

{
  programs.lazygit = {
    enable = true;
    enableFishIntegration = config.programs.fish.enable;
    enableZshIntegration = config.programs.zsh.enable;
    shellWrapperName = "lg";
    settings = {
      gui = {
        promptOnReturn = false;
      };
    };
  };
}
