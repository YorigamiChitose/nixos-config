{ ... }:
{
  imports = [
    ../../modules/common
    ../../modules/desktop
    ../../modules/hardware/desktop-vm.nix
    ./hardware-configuration.nix
    ./packages.nix
  ];

  networking.hostName = "desktop-vm";

  # VirtualBox 的 UEFI 固件 + ESP 在 /boot。
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # sops 的密钥路径由 hostname 推导，首次 switch 前需要准备：
  #   /var/lib/sops-nix/age-system-desktop-vm.key          root:root 0600
  #   ~/.config/sops/age/age-user-yori-desktop-vm.key      yori 0600
  # 测试阶段可直接复制 wsl 的两把私钥并改名；真机 desktop 再生成独立密钥。
  # 密钥缺失时 neededForUsers 无法解密，yori/test 的密码和 ssh 配置都不会生效。

  home-manager.users = {
    yori.imports = [
      ../../home/users/yori
      ../../home/hosts/desktop-vm.nix
    ];

    test.imports = [
      ../../home/users/test
      ../../home/hosts/desktop-vm.nix
    ];
  };
}
