{ config, osConfig, ... }:
{
  imports = [
    ../../common
    ./direnv.nix
    ./fish.nix
    ./git.nix
    ./packages.nix
    ./pi.nix
    ./ssh.nix
  ];

  home.username = "yori";
  home.homeDirectory = osConfig.users.users.${config.home.username}.home;

  # 本仓库位置由主目录推导，不写死用户名或绝对路径；home.sessionVariables 会进
  # hm-session-vars.sh / .fish，登录 shell、fish 与 niri 会话都能读到。
  home.sessionVariables.NIXOS_CONFIG = "${config.home.homeDirectory}/nixos-config";
}
