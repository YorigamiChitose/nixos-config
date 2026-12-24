{ pkgs, ... }:
{
  # 桌面会话常用的系统级工具。用户级 GUI 应用（kitty、waybar、fuzzel、
  # mako、Edge 等）由 Home Manager 模块安装，避免在两处重复；Clash Verge
  # 因为要配系统服务/权限，走 NixOS 模块装在这里。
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

  # Clash Verge Rev：代理客户端（含 mihomo 内核）。
  # TUN 需要 root 服务或网络能力：
  #   serviceMode：启动 clash-verge-service（root），GUI 通过它的 socket
  #                配置 TUN，这是 Linux 上推荐方式。
  #   tunMode：额外给 clash-verge 二进制 cap_net_admin/raw，并把防火墙
  #            checkReversePath 放宽为 loose。
  programs.clash-verge = {
    enable = true;
    serviceMode = true;
    tunMode = true;
  };
}
