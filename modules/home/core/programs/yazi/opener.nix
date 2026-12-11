{
  lib,
  pkgs,
  ...
}:

{
  programs.yazi = {
    extraPackages =
      with pkgs;
      [
        exiftool
        unrar
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        imv
      ];

    settings = {
      opener = {
        imv = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          {
            run = "imv %s";
            orphan = true;
            for = "linux";
            desc = "Open image with imv";
          }
        ];

        unrar = [
          {
            run = "sh -c 'for f do unrar x -o+ -idq \"$f\" || 7zz x -aou -sccUTF-8 \"$f\"; done' sh %s";
            desc = "Extract RAR here";
          }
        ];
      };

      open.prepend_rules =
        lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          {
            mime = "image/*";
            use = "imv";
          }
        ]
        ++ [
          {
            mime = "application/{rar,vnd.rar,x-rar,x-rar-compressed}";
            use = "unrar";
          }
          {
            url = "*.{rar,cbr}";
            use = "unrar";
          }
        ];
    };
  };
}
