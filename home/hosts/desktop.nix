{ ... }:
{
  imports = [ ../desktop ];

  # 内屏 BOE 0x095F：2256x1504@59.999（280x190mm），按 1.5 倍缩放得到
  # 1504x1002 逻辑分辨率。`niri msg outputs` 可查当前值。
  wayland.windowManager.niri.settings.output = {
    _args = [ "eDP-1" ];
    mode = "2256x1504@59.999";
    scale = 1.5;
  };
}
