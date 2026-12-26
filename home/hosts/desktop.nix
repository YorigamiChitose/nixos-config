{ ... }:
{
  imports = [ ../desktop ];

  # 内屏 BOE 0x095F：2256x1504@59.999（280x190mm），按 1.5 倍缩放得到
  # 1504x1002 逻辑分辨率；外接 Xiaomi Mi Monitor（HDMI-A-1）：
  # 2560x1440@119.998，1 倍缩放，摆在内屏左侧。`niri msg outputs` 可查当前值。
  wayland.windowManager.niri.settings._children = [
    {
      output = {
        _args = [ "eDP-1" ];
        mode = "2256x1504@59.999";
        scale = 1.5;
        position._props = {
          x = 2560;
          y = 0;
        };
      };
    }
    {
      output = {
        _args = [ "HDMI-A-1" ];
        mode = "2560x1440@119.998";
        scale = 1;
        position._props = {
          x = 0;
          y = 0;
        };
      };
    }
  ];
}
