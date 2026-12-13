{
  pkgs,
  config,
  ...
}:

let
  core = config.homeCore;
in
{
  home.packages = with pkgs; [
    coreutils
    gnused
    gawk
    curl
    wget
    tree
    rage
    ack
    fzf
    fzy
    dust
    fd
    jq
    ripgrep
    nixfmt

    # self packages
    fuck-agents

    # multi-media
    asciinema
    asciinema-agg
    cliamp
    ffmpeg
    spotify-player

    # desktop-app
    slack
    telegram-desktop
  ];

  targets.genericLinux.enable = core.standalone;
  systemd.user.startServices = "sd-switch";

  home.sessionPath = [
    "$HOME/.yarn/bin"
  ];

  home.shell = {
    enableBashIntegration = config.programs.bash.enable;
    enableFishIntegration = config.programs.fish.enable;
    enableZshIntegration = config.programs.zsh.enable;
    enableNushellIntegration = config.programs.nushell.enable;
    enableIonIntegration = config.programs.ion.enable;
  };

  home.shellAliases = {
    rm = "rm -i";

    # gpg export-backup
    gpg-bp = "gpg --export-options backup --export";
    gpg-rp = "gpg --import-options restore --import";
    gpg-armor = "gpg --armor --export"; # gpg-armor <FINGER_PRINT>

    gpg-bs = "gpg --export-options backup --export-secret-keys";
    gpg-rs = "gpg --pinentry-mode loopback --import-options restore --import";

    gpg-bt = "gpg --export-ownertrust";
    gpg-rt = "gpg --import-ownertrust";

    # git
    git-b = "git branch";
    git-bd = "git branch -d";

    git-fa = "git fetch --all";
    git-fo = "git fetch origin";

    git-r = "git rebase";
    git-rc = "git rebase --continue";
    git-ri = "git rebase --interactive";

    git-s = "git switch";
    git-sc = "git switch -c";

    git-sp = "git stash push -m";
    git-su = "git stash push -u -m";

    git-po = "git pull --ff-only origin";

    git-l = "git log --graph --oneline --all";
    git-ls = "git log --graph --oneline --all --show-signature";
    git-ld = "git log --graph --oneline --all --decorate --stat";
    git-lf = "git log --oneline --all --pretty=format:\"%h%x09%an%x09%ad%x09%s\"";
  };
}
