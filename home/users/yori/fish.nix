{ ... }:
{
  programs.fish = {
    functions = {
      # 提示符：用户@主机、路径、git 分支与状态、虚拟环境名、箭头。
      fish_prompt.body = builtins.readFile ./fish/prompt.fish;

      # 代理开关只影响从这个 fish 启动的命令；GUI 与 niri 启动的程序不继承，
      # 那些走 Clashix 的 TUN 模式。
      proxy-on.body = builtins.readFile ./fish/proxy-on.fish;
      proxy-off.body = builtins.readFile ./fish/proxy-off.fish;
      proxy-toggle.body = builtins.readFile ./fish/proxy-toggle.fish;
      proxy-status.body = builtins.readFile ./fish/proxy-status.fish;
    };

    # 固定配色，不依赖 fish_config 的交互式配置。
    interactiveShellInit = builtins.readFile ./fish/theme.fish;
  };
}
