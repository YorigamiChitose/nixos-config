{ ... }:
{
  imports = [
    ./base.nix
    ./fish.nix
    ./fonts.nix
    ./home-manager.nix
    ./overlays.nix
    ./packages.nix
    ./sops.nix
    ../users
  ];
}
