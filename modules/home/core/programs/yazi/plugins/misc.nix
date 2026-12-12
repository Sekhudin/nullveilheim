{ pkgs, ... }:

let
  plugins = pkgs.yaziPlugins;
in
{
  programs.yazi = {
    extraPackages = with pkgs; [
      exiftool
      mediainfo
    ];

    plugins = {
      chmod.package = plugins.chmod;
      jump-to-char.package = plugins.jump-to-char;
      mount.package = plugins.mount;
      smart-enter.package = plugins.smart-enter;
    };
  };
}
