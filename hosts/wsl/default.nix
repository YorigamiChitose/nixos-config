{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/hardware/wsl.nix
  ];

  networking.hostName = "wsl";

  home-manager.users = {
    yori.imports = [ ../../home/users/yori ];
    test.imports = [ ../../home/users/test ];
  };
}
