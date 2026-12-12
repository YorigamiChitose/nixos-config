# 在 VM 内执行 `sudo nixos-generate-config --show-hardware-config`
# 后，用输出整体替换本文件。
#
# 下面的值按 VirtualBox + UEFI + SATA 的常见布局写成（/dev/sda1 为 ESP，
# /dev/sda2 为根），仅用于让仓库在生成真实硬件配置前仍可 eval。磁盘 UUID
# 与分区号以 VM 内生成的结果为准。
{
  fileSystems."/" = {
    device = "/dev/sda2";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/sda1";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  boot.initrd.availableKernelModules = [
    "ahci"
    "sd_mod"
    "sr_mod"
    "usbhid"
    "usb_storage"
    "ehci_pci"
    "ohci_pci"
    "xhci_pci"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];
}
