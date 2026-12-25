{ pkgs, ... }:
{
  # 编码/终端：Maple 为主，Cascadia 补缺，JetBrains Mono 保底；图标用 Maple 自带的
  # Nerd Font 字形，emoji 由 Noto Color Emoji 兜底。
  # 正文：Noto CJK 打底，思源与文泉驿各挑一种补充。
  fonts.packages = with pkgs; [
    maple-mono."NF-CN"
    cascadia-code
    jetbrains-mono
    noto-fonts-color-emoji

    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    source-han-sans
    source-han-serif
    wqy_zenhei
    wqy_microhei
  ];

  # 供 X11 核心字体与部分 GUI 程序使用。
  fonts.fontDir.enable = true;

  # 顺序即优先级，靠后的只在前者缺字形时补位。
  fonts.fontconfig.defaultFonts = {
    monospace = [
      "Maple Mono NF CN"
      "Cascadia Code"
      "JetBrains Mono"
    ];
    emoji = [
      "Maple Mono NF CN"
      "Noto Color Emoji"
    ];
    sansSerif = [
      "Noto Sans CJK SC"
      "Source Han Sans SC"
      "WenQuanYi Zen Hei"
    ];
    serif = [
      "Noto Serif CJK SC"
      "Source Han Serif SC"
    ];
  };
}
