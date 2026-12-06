{ config, pkgs, ... }:
{
  users.users.test = {
    isNormalUser = true;
    description = "Test account";
    extraGroups = [ ];
    shell = pkgs.fish;

    # 密码哈希由 sops-nix 在 activation 阶段解密（见 modules/common/sops.nix）。
    hashedPasswordFile = config.sops.secrets."test-password".path;
  };
}
