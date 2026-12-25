{ pkgs, ... }:
let
  systemctl = "${pkgs.systemd}/bin/systemctl";
  ip = "${pkgs.iproute2}/bin/ip";

  clashixStatus = pkgs.writeShellScriptBin "clashix-status" ''
    if ! ${systemctl} is-active --quiet clashix.service; then
      printf '{"text":"OFF","class":"off","tooltip":"Clashix service inactive"}\n'
      exit 0
    fi

    if ${ip} link show Meta >/dev/null 2>&1; then
      if ${ip} route show table 2022 2>/dev/null | grep -q '^default via'; then
        printf '{"text":"TUN","class":"on","tooltip":"Clashix service: active\\nTUN: on\\nMixed: 127.0.0.1:7890\\nDashboard: http://127.0.0.1:8080"}\n'
      else
        printf '{"text":"TUN?","class":"warn","tooltip":"Clashix service: active\\nTUN: interface exists but route is missing"}\n'
      fi
    else
      printf '{"text":"PROXY","class":"warn","tooltip":"Clashix service: active\\nTUN: off\\nMixed: 127.0.0.1:7890\\nDashboard: http://127.0.0.1:8080"}\n'
    fi
  '';

  clashixToggle = pkgs.writeShellScriptBin "clashix-toggle" ''
    if ${systemctl} is-active --quiet clashix.service; then
      ${systemctl} start clashix-tun-toggle.service
    else
      ${systemctl} start clashix.service
    fi
  '';

  # 面板地址里带上控制器 secret，打开即可直接连上控制器。
  clashixDashboard = pkgs.writeShellScriptBin "clashix-dashboard" ''
    secret="$(cat /run/secrets/clashix/controller-secret 2>/dev/null || true)"
    if [ -n "$secret" ]; then
      url="http://127.0.0.1:8080/#/setup?hostname=127.0.0.1&port=9090&secret=$secret"
    else
      url="http://127.0.0.1:8080"
    fi
    exec ${pkgs.xdg-utils}/bin/xdg-open "$url"
  '';
in
{
  home.packages = [
    clashixStatus
    clashixToggle
    clashixDashboard
    pkgs.xdg-utils
  ];

  # 左键切 TUN，右键开面板，中键重启 Clashix。
  programs.waybar.settings.mainBar."custom/clashix" = {
    exec = "${clashixStatus}/bin/clashix-status";
    return-type = "json";
    interval = 3;
    tooltip = true;
    on-click = "${clashixToggle}/bin/clashix-toggle";
    on-click-right = "${clashixDashboard}/bin/clashix-dashboard";
    on-click-middle = "${systemctl} restart clashix.service";
  };
}
