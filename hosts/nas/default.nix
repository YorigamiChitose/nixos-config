{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/hardware/nas.nix
  ];

  networking.hostName = "nas";

  # 尚无 hardware-configuration.nix 与 bootloader：在目标机生成后加入 imports，
  # 并按固件补充 boot.loader.*。
  home-manager.users = {
    yori.imports = [ ../../home/users/yori ];
    test.imports = [ ../../home/users/test ];
  };
}
