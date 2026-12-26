{ inputs, ... }:
{
  # nhx：programs.nhx（steelix + Steel 插件）；sops-nix：用户身份运行的 secret 解密；
  # noctalia：桌面 shell 的 Home Manager 模块（只在 desktop 的 user 配置里启用）。
  home-manager.sharedModules = [
    inputs.nhx.homeManagerModules.default
    inputs.sops-nix.homeManagerModules.sops
    inputs.noctalia.homeModules.default
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "hm-backup";
}
