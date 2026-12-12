{ pkgs, ... }:

{
  programs.yazi = {
    extraPackages = with pkgs; [
      imv
    ];

    settings = {
      opener = {
        open-imv = [
          {
            run = ''
              dir="$(dirname "$1")"
              set -- "$dir"/*.{png,jpg,jpeg,webp,gif,bmp,avif,PNG,JPG,JPEG,WEBP,GIF,BMP,AVIF}
              imv -n "$1" "$@"
            '';
            desc = "open with imv";
            orphan = true;
            for = "linux";
          }
        ];
      };

      open.prepend_rules = [
        {
          mime = "image/*";
          use = [
            "open"
            "open-imv"
            "reveal"
          ];
        }
      ];
    };
  };
}
