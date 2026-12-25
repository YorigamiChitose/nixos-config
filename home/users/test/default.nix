{ config, osConfig, ... }:
{
  imports = [ ../../common ];

  home.username = "test";
  home.homeDirectory = osConfig.users.users.${config.home.username}.home;
}
