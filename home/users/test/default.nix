{ config, osConfig, ... }:
{
  imports = [
    ../../common
    ./packages.nix
  ];

  home.username = "test";
  home.homeDirectory = osConfig.users.users.${config.home.username}.home;
}
