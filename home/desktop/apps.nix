{ pkgs, ... }:
{
  # 桌面专属用户级应用。系统级工具放在 modules/desktop/apps.nix。
  home.packages = with pkgs; [
    latest.go-musicfox
    microsoft-edge
    prismlauncher
    vscode
  ];

  # 桌面应用与 tray 里的 fcitx 等 SNI 图标需要 Adwaita symbolic 图标，
  # 系统里只有 hicolor 时会显示成空白。
  gtk = {
    enable = true;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };
}
