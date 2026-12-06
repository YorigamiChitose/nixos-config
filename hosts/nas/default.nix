{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/hardware/nas.nix
    ./packages.nix
  ];

  networking.hostName = "nas";

  # 尚无 hardware-configuration.nix 与 bootloader 配置：在目标机生成后
  # 将其加入 imports，并按固件补充 boot.loader.*。

  home-manager.users = {
    yori.imports = [
      ../../home/users/yori
      ../../home/hosts/nas.nix
    ];

    test.imports = [
      ../../home/users/test
      ../../home/hosts/nas.nix
    ];
  };
}
