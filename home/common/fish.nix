{ ... }:
{
  # 别名（ls/ll/la/lla/lt）由 programs.eza 提供，见 home/common/eza.nix。
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';
  };
}
