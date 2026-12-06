{ ... }:
{
  # 物理机带屏幕：图形/音频基础骨架。
  # 具体桌面环境、显卡驱动、显示器布局在目标机上再补。
  services.xserver.enable = true;
  services.libinput.enable = true;

  hardware.graphics.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  networking.networkmanager.enable = true;

  users.users.yori.extraGroups = [ "networkmanager" ];
}
