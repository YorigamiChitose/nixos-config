{ config, pkgs, ... }:
{
  users.users.yori = {
    isNormalUser = true;
    description = "Yori";
    # 固定 uid：自动分配按用户名排序，新机器上 test 会拿到 1000。
    # 安装时要在 chroot 里预置 yori 的 age 私钥（chown 1000），故不能漂移。
    uid = 1000;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;

    # 密码哈希由 sops-nix 在 activation 阶段解密（见 modules/common/sops.nix）。
    hashedPasswordFile = config.sops.secrets."yori-password".path;

    # 公钥不写在这里：改由 sops 解密到 /run/secrets/ssh/authorized_keys-yori，
    # 见 modules/common/sops.nix 与 modules/hardware/nas.nix。
  };
}
