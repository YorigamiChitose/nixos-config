{ pkgs, ... }:
{
  # 桌面专属用户级应用。系统级工具放在 modules/desktop/apps.nix。
  home.packages = with pkgs; [
    microsoft-edge
  ];
}
