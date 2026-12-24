{ config, inputs, ... }:
let
  usersSopsFile = ../../secrets/users/users.yaml;
  sshSopsFile = ../../secrets/users/ssh.yaml;

  # 每台主机一把独立的 age 密钥；文件名带主机名，备份时一眼能看出是哪台机器的。
  systemAgeKey = "/var/lib/sops-nix/age-system-${config.networking.hostName}.key";
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  # 系统级密钥只有 root 可读：neededForUsers 类 secret 在创建用户之前解密，
  # 那时读不到用户 HOME 下的密钥。文件在仓库之外，需离线备份；权限 600 root:root。
  sops.age.keyFile = systemAgeKey;

  # 构建时校验 secrets/ 里文件的 age 接收者，避免提交后才发现某台机器解不开。
  sops.validateSopsFiles = true;

  # 用户密码哈希：创建用户之前就要可读，因此用 neededForUsers，
  # 解密后落在 /run/secrets-for-users/<name>，权限 0400。
  sops.secrets."yori-password" = {
    sopsFile = usersSopsFile;
    neededForUsers = true;
    mode = "0400";
  };

  sops.secrets."test-password" = {
    sopsFile = usersSopsFile;
    neededForUsers = true;
    mode = "0400";
  };

  # 登录公钥不在 Nix 配置里明文出现（否则会随配置进入 store 与 git），
  # 改为 activation 阶段解密到 /run/secrets/，再由 sshd 的 authorizedKeysFiles 读取。
  # 注意：这一步失败会导致无法用该公钥登录，headless 主机需要控制台兜底。
  sops.secrets."ssh/authorized_keys" = {
    sopsFile = sshSopsFile;
    key = "authorized_keys";
    path = "/run/secrets/ssh/authorized_keys-yori";
    mode = "0400";
  };
}
