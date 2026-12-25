{ config, pkgs, ... }:
{
  programs.niri.enable = true;

  # 文本登录器：只负责登录，不引入 Qt/GNOME 桌面栈。
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${config.programs.niri.package}/bin/niri-session";
  };
}
