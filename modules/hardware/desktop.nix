{
  pkgs,
  ...
}:
{
  # Acer Swift SF313-53：i5-1135G7（Tiger Lake / Iris Xe）、Intel AX201、NVMe。

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;

  # Iris Xe 的 VA-API 硬件编解码：intel-media-driver 提供 iHD，vpl-gpu-rt 是 oneVPL。
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
    vpl-gpu-rt
  ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  services.fstrim.enable = true;
  services.thermald.enable = true;

  # 内置键盘把数字键叠在 U/I/O/J/K/L 上（Fn+F12 切换的“小键盘模式”），是否生效
  # 取决于 NumLock 标志。niri 侧不打开 NumLock（见 home/desktop/niri.nix），这里
  # 开机再对所有 VT 清一次并改写默认值，tuigreet 与后续会话都不会继承打开状态。
  systemd.services.numlock-off = {
    description = "Disable NumLock on all virtual consoles";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-vconsole-setup.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      for tty in /dev/tty{1..12}; do
        [ -c "$tty" ] || continue
        ${pkgs.kbd}/bin/setleds -D -num < "$tty" || true
      done
    '';
  };
}
