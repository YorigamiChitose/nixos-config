{ inputs, ... }:
{
  # unstable：非 nixpkgs 26.11 提供的包。
  # latest：仓库内自行维护、直接跟踪 GitHub release 的包。
  # 只新增属性名，不覆盖 nixpkgs 已有属性。
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        inherit (prev) config;
      };

      latest = {
        go-musicfox = final.callPackage ../../pkgs/latest/go-musicfox { };
      };
    })
  ];
}
