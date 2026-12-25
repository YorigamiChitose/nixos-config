{ config, osConfig, ... }:
let
  # 用户级 age 密钥在仓库之外，文件名带用户名与主机名。
  userAgeKey = "${config.home.homeDirectory}/.config/sops/age/age-user-${config.home.username}-${osConfig.networking.hostName}.key";

  sshSopsFile = ../../../secrets/users/ssh.yaml;
in
{
  # Home Manager 以 yori 身份解密，不能用 root-only 的系统密钥。
  sops.age.keyFile = userAgeKey;

  # sops CLI 默认只找 ~/.config/sops/age/keys.txt，改名后要显式指定。
  home.sessionVariables.SOPS_AGE_KEY_FILE = userAgeKey;

  sops.secrets = {
    # 私钥解密回 ~/.ssh/id_ed25519，ssh / git 直接使用。
    "ssh/id_ed25519" = {
      sopsFile = sshSopsFile;
      key = "id_ed25519";
      path = "${config.home.homeDirectory}/.ssh/id_ed25519";
      mode = "0600";
    };

    # 公钥与私钥共用一个加密文件，避免明文与密文两套规则。
    "ssh/id_ed25519.pub" = {
      sopsFile = sshSopsFile;
      key = "id_ed25519.pub";
      path = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      mode = "0644";
    };
  };
}
