{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/desktop
    ../../modules/hardware/desktop.nix
    ./packages.nix
  ];

  networking.hostName = "desktop";

  # 真机还需要：
  #   - ./hardware-configuration.nix（目标机 nixos-generate-config 生成）
  #   - boot.loader.*（UEFI 时通常 systemd-boot）
  #   - modules/hardware/desktop.nix 中的 GPU/固件/微码
  # 见 TODO.md 的部署 desktop 清单。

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
