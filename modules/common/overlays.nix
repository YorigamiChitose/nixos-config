{ inputs, ... }:
{
  # 非 nixpkgs 26.05 提供的稳定版软件的入口：pkgs.unstable.<name>。
  # 只新增属性名，不覆盖 nixpkgs 已有属性，避免污染依赖闭包。
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        inherit (prev) config;
      };
    })
  ];
}
