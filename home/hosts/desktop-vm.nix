{ ... }:
{
  imports = [ ../desktop ];

  # VirtualBox 的虚拟输出；niri msg outputs 显示为 Virtual-1。
  wayland.windowManager.niri.settings.output = {
    _args = [ "Virtual-1" ];
    mode = "1920x1080@60.000";
    scale = 1.0;
  };
}
