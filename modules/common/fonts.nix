{ pkgs, ... }:
{
  # 编码/终端：Maple 为主，Cascadia 补缺，JetBrains Mono 作为纯文字保底；
  # 图标用 Maple 自带的 Nerd Font 字形，emoji/彩色图标由 Noto Color Emoji 兜底。
  # 非编码文字（sansSerif/serif）：Noto CJK 打底，思源与文泉驿各挑一种作补充。
  fonts.packages = with pkgs; [
    # 编码与终端
    maple-mono."NF-CN"
    cascadia-code
    jetbrains-mono
    noto-fonts-color-emoji

    # 正文文字
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    source-han-sans # 思源黑体（super OTC，含 SC）
    source-han-serif # 思源宋体（super OTC，含 SC）
    wqy_zenhei # 文泉驿正黑
    wqy_microhei # 文泉驿微米黑
  ];

  # 生成 /run/current-system/sw/share/X11/fonts 链接，供 X11 核心字体与部分 GUI 程序使用
  fonts.fontDir.enable = true;

  # 默认字体族：写成 <alias><prefer> 的列表，顺序即优先级，靠后的只在前者缺字形时补位。
  fonts.fontconfig.defaultFonts = {
    monospace = [
      "Maple Mono NF CN" # 首选：西文 + 中文 + 图标 + 连字
      "Cascadia Code" # 补缺：字母形态与连字
      "JetBrains Mono" # 保底：纯文字
    ];
    emoji = [
      "Maple Mono NF CN"
      "Noto Color Emoji"
    ];
    sansSerif = [
      "Noto Sans CJK SC" # 打底：覆盖最全
      "Source Han Sans SC" # 思源黑体
      "WenQuanYi Zen Hei" # 文泉驿正黑
    ];
    serif = [
      "Noto Serif CJK SC" # 打底：覆盖最全
      "Source Han Serif SC" # 思源宋体
    ];
  };
}
