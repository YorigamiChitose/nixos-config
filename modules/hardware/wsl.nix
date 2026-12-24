{ inputs, ... }:
{
  imports = [
    inputs.nixos-wsl.nixosModules.default
  ];

  wsl = {
    enable = true;
    defaultUser = "yori";
  };

  # 允许通用动态链接二进制运行，例如 VS Code server。
  programs.nix-ld.enable = true;
}
