{ inputs, ... }:
{
  imports = [
    ./base.nix
    ./clashix
    ./niri.nix
    inputs.clashix.nixosModules.clashix
  ];
}
