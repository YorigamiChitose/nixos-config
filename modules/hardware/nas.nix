{ ... }:
{
  # 无屏幕纯 SSH：不启用图形界面。
  services.xserver.enable = false;

  services.openssh = {
    enable = true;
    openFirewall = true;

    # 公钥来自 sops 解密结果（modules/common/sops.nix），配置里不出现明文公钥。
    authorizedKeysFiles = [ "/run/secrets/ssh/authorized_keys-yori" ];
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
}
