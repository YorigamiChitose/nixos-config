{ config, pkgs, ... }:
{
  users.users = {
    yori = {
      isNormalUser = true;
      description = "Yori";
      # 固定 uid：自动分配按用户名排序，新机器上 test 会先拿到 1000。
      # 安装时要在 chroot 里预置 yori 的 age 私钥（chown 1000），故不能漂移。
      uid = 1000;
      extraGroups = [ "wheel" ];
      shell = pkgs.fish;
      hashedPasswordFile = config.sops.secrets."yori-password".path;
    };

    test = {
      isNormalUser = true;
      description = "Test account";
      uid = 1001;
      shell = pkgs.fish;
      hashedPasswordFile = config.sops.secrets."test-password".path;
    };
  };
}
