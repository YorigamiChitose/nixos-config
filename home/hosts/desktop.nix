{ ... }:
{
  imports = [ ../desktop ];

  # 真机占位：部署后执行 `niri msg outputs`，按实际 connector 和
  # 刷新率替换 DP-1 / 120.000。Niri 找不到该输出时会忽略此段。
  wayland.windowManager.niri.settings.output = {
    _args = [ "DP-1" ];
    mode = "2560x1440@120.000";
    scale = 1.0;
  };
}
