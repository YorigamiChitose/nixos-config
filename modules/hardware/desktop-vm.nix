{ ... }:
{
  # Windows 上的 VirtualBox 测试机。
  # 提供 vboxguest / vboxsf / 剪贴板 / 拖放等 guest 集成。
  virtualisation.virtualbox.guest.enable = true;

  # Wayland 合成器需要 DRM；VirtualBox 的 VMSVGA（或 3D 加速）会提供
  # /dev/dri。若 niri 起不来，先在 VM 里检查：
  #   ls /dev/dri
  #   dmesg | grep -i -E 'drm|vbox|vmwgfx'
}
