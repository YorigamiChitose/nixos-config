{ config, pkgs, ... }:
{
  users.users.yori = {
    isNormalUser = true;
    description = "Yori";
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;

    # 密码哈希由 sops-nix 在 activation 阶段解密（见 modules/common/sops.nix）。
    hashedPasswordFile = config.sops.secrets."yori-password".path;

    # 公钥不写在这里：改由 sops 解密到 /run/secrets/ssh/authorized_keys-yori，
    # 见 modules/common/sops.nix 与 modules/hardware/nas.nix。
  };
}
