{ ... }:

{
  perSystem = { pkgs, ... }: {
    packages = {
      fuck-agents = pkgs.callPackage ./fuck-agents.nix { };
    };
  };
}
