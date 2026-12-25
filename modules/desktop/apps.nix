{ pkgs, ... }:
{
  # 桌面会话的系统级工具；用户级 GUI 应用在 home/desktop/。
  environment.systemPackages = with pkgs; [
    swaybg
    swaylock
    swayidle
    wl-clipboard
    grim
    slurp
    swappy
    pavucontrol
    brightnessctl
    playerctl
    networkmanagerapplet
  ];
}
