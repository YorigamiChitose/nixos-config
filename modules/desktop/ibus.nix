{ pkgs, ... }:
{
  # 临时试用 IBus + Rime（雾凇拼音）。想回到 fcitx5：
  #   1. 注释掉 modules/desktop/default.nix 里的 ./ibus.nix
  #   2. 恢复 home/desktop/default.nix 里的 ./fcitx5.nix
  #
  # IBus 依赖 dconf（modules/desktop/base.nix 已开启）。引擎列表、
  # rime 方案、Wayland IM 的启动和 rime 重新部署都在
  # home/desktop/ibus.nix 里。
  i18n.inputMethod = {
    enable = true;
    type = "ibus";

    ibus = {
      engines = [
        (pkgs.ibus-engines.rime.override {
          rimeDataPkgs = [ pkgs.rime-ice ];
        })
      ];

      # 纯 Wayland 下应用走 text-input 协议（kitty、GTK4、Qt6 都支持），
      # 所以不设置 QT_IM_MODULE。GTK_IM_MODULE 也不能设，否则 ibus 的
      # Wayland 面板会报警告说候选框位置会错乱，应用应该走合成器转发。
      waylandFrontend = true;
    };
  };

  # XMODIFIERS=@im=ibus 由 ibus 模块设置，XWayland 应用继续走 XIM。
}
