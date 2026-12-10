{ config, ... }:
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

  # 登录完全依赖 sops 解密出来的公钥：如果哪天删掉上面那行 authorizedKeysFiles，
  # 配置仍能构建，但机器会把人锁在门外。
  assertions = [
    {
      assertion = builtins.elem "/run/secrets/ssh/authorized_keys-yori" config.services.openssh.authorizedKeysFiles;
      message = "sshd 已启用，但 authorizedKeysFiles 未指向 sops 解密结果，登录会被锁死";
    }
  ];
}
