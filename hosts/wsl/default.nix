{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/hardware/wsl.nix
    ./packages.nix
  ];

  networking.hostName = "wsl";

  home-manager.users = {
    yori.imports = [
      ../../home/users/yori
      ../../home/hosts/wsl.nix
    ];

    test.imports = [
      ../../home/users/test
      ../../home/hosts/wsl.nix
    ];
  };
}
