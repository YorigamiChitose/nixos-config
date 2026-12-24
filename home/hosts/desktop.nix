{ ... }:
{
  imports = [ ../desktop ];

  # Acer Swift SF313-53 的内屏（BOE 0x095F）：
  #   niri msg outputs -> eDP-1, 2256x1504@59.999, 280x190mm
  # 2256x1504 在 13.5" 上按 1.5 倍缩放得到 1504x1002 逻辑分辨率。
  wayland.windowManager.niri.settings.output = {
    _args = [ "eDP-1" ];
    mode = "2256x1504@59.999";
    scale = 1.5;
  };
}
