{
  config,
  lib,
  inputs,
  ...
}:
let
  usersSopsFile = ../../secrets/users/users.yaml;
  sshSopsFile = ../../secrets/users/ssh.yaml;

  # 每台主机一把独立密钥，文件名带主机名，备份时一眼能看出是哪台机器的。
  systemAgeKey = "/var/lib/sops-nix/age-system-${config.networking.hostName}.key";
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  # neededForUsers 类 secret 在创建用户之前解密，那时读不到用户 HOME 下的密钥，
  # 因此系统级密钥只有 root 可读（0600），且必须在仓库之外离线备份。
  sops.age.keyFile = systemAgeKey;

  # 构建时校验接收者，避免提交后才发现某台机器解不开。
  sops.validateSopsFiles = true;

  sops.secrets =
    lib.genAttrs [ "yori-password" "test-password" ] (_: {
      sopsFile = usersSopsFile;
      neededForUsers = true;
      mode = "0400";
    })
    // {
      # 公钥不写在配置里（否则会进 store 与 git），改为解密到 /run/secrets/，
      # 由 sshd 的 authorizedKeysFiles 读取。解密失败会导致公钥登录不可用。
      "ssh/authorized_keys" = {
        sopsFile = sshSopsFile;
        key = "authorized_keys";
        path = "/run/secrets/ssh/authorized_keys-yori";
        mode = "0400";
      };
    };
}
