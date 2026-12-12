{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = with pkgs; [ fcitx5-rime ];

      # Niri 支持 Wayland text-input；fcitx5 用 Wayland 前端，GTK 应用
      # 仍由 Home Manager 写入 gtk-im-module=fcitx。
      waylandFrontend = true;

      settings.inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "rime";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "rime";
      };
    };
  };

}
