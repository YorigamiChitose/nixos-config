{ inputs, ... }:
{
  imports = [
    ./apps.nix
    ./base.nix
    ./niri.nix
    inputs.clashix.nixosModules.clashix
    ./clashix
  ];
}
