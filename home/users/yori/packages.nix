{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gh
    unstable.pi-coding-agent
  ];
}
