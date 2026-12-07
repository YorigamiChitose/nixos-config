{ pkgs, ... }:
{
  # 系统级字体：中文字体 + 等宽编程字体（Nerd Font 补丁版与上游 Cascadia Code）。
  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    nerd-fonts.jetbrains-mono
    cascadia-code
    # 只提供图标符号，可与任意字体搭配
    nerd-fonts.symbols-only
  ];

  # 生成 /run/current-system/sw/share/X11/fonts 链接，供 X11 核心字体与部分 GUI 程序使用
  fonts.fontDir.enable = true;

  # 默认字体族：等宽优先 Nerd Font，中文回退到 Noto CJK
  fonts.fontconfig.defaultFonts = {
    monospace = [
      "JetBrainsMono Nerd Font"
      "Noto Sans Mono CJK SC"
    ];
    sansSerif = [ "Noto Sans CJK SC" ];
    serif = [ "Noto Serif CJK SC" ];
  };
}
