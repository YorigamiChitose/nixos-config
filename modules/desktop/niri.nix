{ config, pkgs, ... }:
{
  # niri 提供 niri-session、Wayland 会话、portal 与 gnome-keyring 的默认配置。
  programs.niri.enable = true;

  # 轻量文本登录器：只负责登录，不额外引入 Qt/GNOME 桌面栈。
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${config.programs.niri.package}/bin/niri-session";
  };
}
