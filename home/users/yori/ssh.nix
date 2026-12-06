{ config, osConfig, ... }:
let
  # 用户级 age 密钥在仓库之外；文件名带用户名与主机名，备份时能直接区分。
  userAgeKey = "${config.home.homeDirectory}/.config/sops/age/age-user-${config.home.username}-${osConfig.networking.hostName}.key";

  sshSopsFile = ../../../secrets/users/ssh.yaml;
in
{
  # Home Manager 以 yori 身份解密，因此不能用 root-only 的系统密钥。
  sops.age.keyFile = userAgeKey;

  # sops CLI 默认只找 ~/.config/sops/age/keys.txt，改名后要显式告诉它用哪个密钥。
  home.sessionVariables.SOPS_AGE_KEY_FILE = userAgeKey;

  # 私钥：解密后写回 ~/.ssh/id_ed25519，ssh / git 默认就会使用它。
  sops.secrets."ssh/id_ed25519" = {
    sopsFile = sshSopsFile;
    key = "id_ed25519";
    path = "${config.home.homeDirectory}/.ssh/id_ed25519";
    mode = "0600";
  };

  # 公钥：与私钥放在同一个加密文件里，避免"有的加密有的明文"两套规则；
  # 部署后 ~/.ssh/id_ed25519.pub 由 sops-nix 写入，方便日后取用。
  sops.secrets."ssh/id_ed25519.pub" = {
    sopsFile = sshSopsFile;
    key = "id_ed25519.pub";
    path = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
    mode = "0644";
  };
}
