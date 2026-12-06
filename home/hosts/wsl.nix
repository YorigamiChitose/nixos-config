{ pkgs, ... }:
{
  # WSL 专属的 Home Manager 配置。

  home.packages = [
    # 来自 nixpkgs-unstable，经 overlays.nix 暴露为 pkgs.unstable。
    pkgs.unstable.pi-coding-agent
  ];
}
