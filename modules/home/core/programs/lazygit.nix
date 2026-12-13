{ ... }:

{
  programs.lazygit = {
    enable = true;
    shellWrapperName = "lg";
    settings = {
      promptToReturnFromSubprocess = false;
    };
  };
}
