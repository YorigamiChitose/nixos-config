{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/hardware/desktop.nix
    ./packages.nix
  ];

  networking.hostName = "desktop";

  # 尚无 hardware-configuration.nix 与 bootloader 配置：在目标机生成后
  # 将其加入 imports，并按固件补充 boot.loader.*。

  home-manager.users = {
    yori.imports = [
      ../../home/users/yori
      ../../home/hosts/desktop.nix
    ];

    test.imports = [
      ../../home/users/test
      ../../home/hosts/desktop.nix
    ];
  };
}
