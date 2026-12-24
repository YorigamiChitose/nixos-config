{ pkgs, ... }:
{
  # Acer Swift SF313-53：i5-1135G7（Tiger Lake / Iris Xe）、Intel AX201 无线、
  # NVMe 系统盘。其余通用配置来自 modules/common 与 modules/desktop。

  # 无线网卡、蓝牙、GPU 需要的非自由固件。
  hardware.enableRedistributableFirmware = true;

  # Tiger Lake 的 CPU 微码。
  hardware.cpu.intel.updateMicrocode = true;

  # Iris Xe 的 VA-API 硬件解码/编码：
  #   intel-media-driver 提供 iHD 驱动，vpl-gpu-rt 是 oneVPL 运行时。
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
    vpl-gpu-rt
  ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # SSD 定期 TRIM。
  services.fstrim.enable = true;

  # Intel 笔记本的散热守护进程，按温度调节平台功耗。
  services.thermald.enable = true;
}
