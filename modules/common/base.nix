{ lib, ... }:
{
  system.stateVersion = "26.05";

  # steel-pty（steelix 终端插件）在 nhx 里标记为 unfree，按名字精确放行。
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "steel-pty" ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
    # 新入库的路径自动硬链接去重。已有路径仍需一次 nix store optimise。
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    # 保留最近 5 代（含当前）。
    options = "--delete-generations +5";
  };

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";
}
