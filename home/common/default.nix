{ lib, ... }:
{
  imports = [
    ./development.nix
    ./eza.nix
    ./fish.nix
    ./nhx.nix
    ./packages.nix
  ];

  home.stateVersion = "26.05";

  # EDITOR/VISUAL 指向 hx（nhx 没有 defaultEditor 选项）；nano 由系统级 programs.nano 提供。
  home.sessionVariables = {
    EDITOR = lib.mkDefault "hx";
    VISUAL = lib.mkDefault "hx";
  };
}
