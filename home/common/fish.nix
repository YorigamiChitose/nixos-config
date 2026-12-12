{ ... }:
{
  programs.fish = {
    enable = true;

    # ls/ll/la/lla/lt 由 programs.eza（home/common/eza.nix）统一提供。

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';
  };
}
