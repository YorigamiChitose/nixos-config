{ pkgs, ... }:
{
  # 桌面会话常用的系统级工具。用户级 GUI 应用（kitty、waybar、fuzzel、
  # mako、Edge 等）由 Home Manager 模块安装，避免在两处重复。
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
