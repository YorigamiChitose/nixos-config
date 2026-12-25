{ inputs, ... }:
{
  # nhx：programs.nhx（steelix + Steel 插件）；sops-nix：用户身份运行的 secret 解密。
  home-manager.sharedModules = [
    inputs.nhx.homeManagerModules.default
    inputs.sops-nix.homeManagerModules.sops
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "hm-backup";
}
