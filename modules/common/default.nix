{ ... }:
{
  imports = [
    ./base.nix
    ./fish.nix
    ./home-manager.nix
    ./overlays.nix
    ./packages.nix
    ./sops.nix
    ../users
  ];
}
