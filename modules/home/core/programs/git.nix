{
  config,
  pkgs,
  ...
}:

let
  homeDirectory = config.home.homeDirectory;
in
{
  home.packages = with pkgs; [
    git-filter-repo
  ];

  programs.git = {
    enable = true;
    settings = {
      rerere.enable = true;
      commit.gpgSign = true;
      difftool.prompt = false;
      gpg.program = "gpg";
      init.defaultBranch = "main";
      pull.ff = "only";
      diff.tool = "vimdiff";
      merge.tool = "vimdiff";
      include.path = "${homeDirectory}/.config/git/identities.gitconfig";
      url = {
        "git@gitlab.com:".insteadOf = "https://gitlab.com/";
        "git@bitbucket.org:".insteadOf = "https://bitbucket.org/";

      };
    };
  };
}
