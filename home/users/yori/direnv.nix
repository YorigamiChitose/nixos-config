{ ... }:
{
  # 进入目录时按 .envrc 加载环境，nix-direnv 提供带缓存与 gcroot 的 use_flake。
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = true;

    # 只保留结果与错误提示，不逐条打印加载前后的变量 diff。
    config.global = {
      hide_env_diff = true;
      warn_timeout = "5s";
    };
  };
}
