{ ... }:
{
  # 别名由模块提供：ls、ll、la、lla、lt（eza --tree）。
  # lt 只是 eza 的树视图，与 tree 命令并存，参数也不同（--level=N vs -L N）。
  programs.eza = {
    enable = true;
    enableFishIntegration = true;

    # auto：管道/重定向时自动降级为纯文本。终端缺 Nerd Font 字形时改 null。
    icons = "auto";

    # 列表里标出 modified / staged / ignored。
    git = true;

    extraOptions = [
      "--header" # 只有 -l 时也显示列名
      "--time-style=long-iso" # 固定 2025-01-02 14:03，比 ls 的 "Jan 2 14:03" 好排序
    ];
  };
}
