{ lib, ... }:
{
  system.stateVersion = "26.05";

  # steel-pty（steelix 终端插件）在 nhx 里标记为 unfree；microsoft-edge 与 vscode 只在 desktop 用。
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steel-pty"
      "microsoft-edge"
      "vscode"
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
    auto-optimise-store = true;
  };

  # nix-collect-garbage 已不支持按代数清理，只能按时间；按数量用 nix-env 手动清理。
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  time.timeZone = "Asia/Shanghai";

  # 界面与提示英文，日期、排序、纸张与度量用中文。
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TIME = "zh_CN.UTF-8";
    LC_COLLATE = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
  };
}
