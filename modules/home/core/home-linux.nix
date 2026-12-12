{
  pkgs,
  lib,
  ...
}:

{
  home = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    packages = with pkgs; [
      fswatch
      imv
      shellApplication.copy
      shellApplication.paste
      shellApplication.fuck-systemctl

      # desktop-app
      wpsoffice
    ];
  };
}
