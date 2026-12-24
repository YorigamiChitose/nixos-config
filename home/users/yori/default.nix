{ config, osConfig, ... }:
{
  imports = [
    ../../common
    ./direnv.nix
    ./fish.nix
    ./git.nix
    ./packages.nix
    ./pi.nix
    ./ssh.nix
  ];

  home.username = "yori";
  home.homeDirectory = osConfig.users.users.${config.home.username}.home;
}
