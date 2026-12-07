{ pkgs, ... }:
{
  home.packages = with pkgs; [
    fastfetch
    ripgrep
    fd
    bat
    fzf
    yazi
    just
    typst
  ];
}
