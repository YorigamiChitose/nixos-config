{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # 26.05 的 2.63.1 在 WSL 2.9.3+ 上会把 /mnt/wslg/versions.txt 整段当成 WM 版本号输出。
    unstable.fastfetch
    ripgrep
    fd
    bat
    fzf
    yazi
    just
    # 26.05 是 0.14.2，这里取 unstable 的 0.15.1。
    unstable.typst
  ];
}
