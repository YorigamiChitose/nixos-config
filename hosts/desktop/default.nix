{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/desktop
    ../../modules/hardware/desktop.nix
    ./hardware-configuration.nix
    ./packages.nix
  ];

  networking.hostName = "desktop";

  # UEFI + systemd-boot。真机若为 BIOS/legacy，
  # 改用 boot.loader.grub.devices（或 mirroredBoots）。
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # sops 的密钥路径由 hostname 推导，首次 switch 前需要准备：
  #   /var/lib/sops-nix/age-system-desktop.key         root:root 0600
  #   ~/.config/sops/age/age-user-yori-desktop.key     yori 0600
  # 缺失时 neededForUsers 无法解密，yori/test 的密码和 ssh 配置都不会生效。
  # 部署步骤见 README「desktop 真机」。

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
