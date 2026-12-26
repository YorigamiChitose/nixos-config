{ pkgs, ... }:
{
  # 与桌面环境无关的图形/音频/网络基础。
  services.xserver.enable = true;
  services.libinput.enable = true;
  hardware.graphics.enable = true;

  # PipeWire 以实时优先级运行，桌面音频更稳。
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  networking.networkmanager.enable = true;
  users.users.yori.extraGroups = [
    "networkmanager"
    "video"
  ];

  hardware.bluetooth.enable = true;

  # pi 在 Wayland 下通过 wl-copy / wl-paste 访问剪贴板；Noctalia 自己的剪贴板
  # 服务不提供命令行工具，这里保留 wl-clipboard 作为 CLI 依赖。
  environment.systemPackages = [ pkgs.wl-clipboard ];

  # Noctalia 直接写 sysfs backlight。让 video 组可写，替代 brightnessctl。
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/%k/brightness"
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
  '';

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  programs.dconf.enable = true;

  # Electron/Chromium 系应用优先走 Wayland。
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  services.xserver.xkb.layout = "us";
  console.keyMap = "us";
}
