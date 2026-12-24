{ config, pkgs, ... }:
{
  users.users.test = {
    isNormalUser = true;
    description = "Test account";
    # 固定 uid，避免与 yori 的 1000 在自动分配时互换。
    uid = 1001;
    extraGroups = [ ];
    shell = pkgs.fish;

    # 密码哈希由 sops-nix 在 activation 阶段解密（见 modules/common/sops.nix）。
    hashedPasswordFile = config.sops.secrets."test-password".path;
  };
}
