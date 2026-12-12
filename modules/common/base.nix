{ lib, ... }:
{
  system.stateVersion = "26.05";

  # steel-pty（steelix 终端插件）在 nhx 里标记为 unfree，
  # microsoft-edge 只在 desktop 使用，均按名字精确放行。
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steel-pty"
      "microsoft-edge"
    ];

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
    # nix 2.36 的 nix-collect-garbage 不再支持 --delete-generations，
    # 时间策略是唯一可用的自动清理方式；按数量清理用 nix-env --delete-generations +N 手动执行。
    options = "--delete-older-than 14d";
  };

  time.timeZone = "Asia/Shanghai";

  # 界面与提示保持英文（LANG），只把日期、排序、纸张与度量交给中文 locale。
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TIME = "zh_CN.UTF-8";
    LC_COLLATE = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
  };
}
