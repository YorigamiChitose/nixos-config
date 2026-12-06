{ inputs, ... }:
{
  # nhx 提供 programs.nhx（steelix + Steel 插件声明式管理）；sops-nix 提供
  # Home Manager 侧的 secret 解密（用户身份运行，用用户级 age 密钥）。
  home-manager.sharedModules = [
    inputs.nhx.homeManagerModules.default
    inputs.sops-nix.homeManagerModules.sops
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "hm-backup";
}
