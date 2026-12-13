{ ... }:

{
  programs.atuin = {
    enable = true;
    settings = {
      history_filter = [
        "^\\s+"
        "^ls$"
        "^ll$"
        "^cd$"
        "^cd\\.\\.$"
        "^clear$"
        "^exit$"
        "^history$"
        "^jobs$"
        "^.*(password|passwd|pass|token|secret|key).*"
        "^rm -rf /"
        "^kill -9.*"
      ];
    };
  };
}
