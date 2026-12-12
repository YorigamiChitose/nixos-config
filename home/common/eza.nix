{ ... }:
{
  # ls 的现代替代：图标 + git 状态 + 目录优先 + 固定的 long 格式头部。
  # 别名由模块给出：ls、ll、la、lla、lt（eza --tree），不再在 fish.nix 里手写。
  # tree 命令保留不动：lt 只是 eza 的树视图，参数名也不同（--level=N 而非 -L N）。
  programs.eza = {
    enable = true;
    enableFishIntegration = true;

    # auto：管道/重定向时自动降级，日志与屏幕阅读器里不会塞图标。
    # 终端缺 Nerd Font 字形时（例如 WSL 的 Windows Terminal 未装 Maple Mono NF CN）
    # 图标会变方块，改成 null 即可。
    icons = "auto";

    # 列表里标出 modified / staged / ignored。
    git = true;

    extraOptions = [
      "--header" # 只有 -l 时也显示列名
      "--time-style=long-iso" # 固定 2025-01-02 14:03，比 ls 的 "Jan 2 14:03" 好排序
    ];
  };
}
