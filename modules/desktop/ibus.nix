{ pkgs, ... }:
{
  # 临时试用 IBus + Rime（雾凇拼音）。想回到 fcitx5：
  #   1. 注释掉 modules/desktop/default.nix 里的 ./ibus.nix
  #   2. 恢复 home/desktop/default.nix 里的 ./fcitx5.nix
  #
  # IBus 依赖 dconf（modules/desktop/base.nix 已开启）。引擎列表、
  # rime 方案和 rime 重新部署都在 home/desktop/ibus.nix 里。
  i18n.inputMethod = {
    enable = true;
    type = "ibus";

    ibus.engines = [
      (pkgs.ibus-engines.rime.override {
        rimeDataPkgs = [ pkgs.rime-ice ];
      })
    ];
  };

  # NixOS 的 ibus 模块只设置 XMODIFIERS 和 QT_IM_MODULE（Wayland 前端
  # 关闭时），GTK 侧要自己指定，否则 GTK 应用不会加载 im-ibus。
  environment.sessionVariables.GTK_IM_MODULE = "ibus";
}
