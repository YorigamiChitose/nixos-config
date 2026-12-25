{ config, ... }:
let
  authorizedKeysFile = "/run/secrets/ssh/authorized_keys-yori";
in
{
  # 无屏幕纯 SSH：不启用图形界面。
  services.xserver.enable = false;

  services.openssh = {
    enable = true;
    openFirewall = true;

    # 公钥来自 sops 解密结果（modules/common/sops.nix），配置里不出现明文公钥。
    authorizedKeysFiles = [ authorizedKeysFile ];
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # 登录完全依赖上面那个文件：删掉它配置仍能构建，但机器会把人锁在门外。
  assertions = [
    {
      assertion = builtins.elem authorizedKeysFile config.services.openssh.authorizedKeysFiles;
      message = "sshd 已启用，但 authorizedKeysFiles 未指向 sops 解密结果，登录会被锁死";
    }
  ];
}
