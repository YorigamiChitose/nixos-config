{ inputs, ... }:
{
  imports = [
    ./apps.nix
    ./base.nix
    ./clashix
    ./niri.nix
    inputs.clashix.nixosModules.clashix
  ];
}
