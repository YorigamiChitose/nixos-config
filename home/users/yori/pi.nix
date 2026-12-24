{
  config,
  lib,
  pkgs,
  ...
}:
let
  piDir = "${config.home.homeDirectory}/.pi/agent";

  # 只加密 API key；模型和默认设置跟随仓库。
  authSecret = ../../../secrets/users/pi.yaml;

  modelsFile = ./pi/models.json;
  settingsFile = ./pi/settings.json;

  # 仓库配置优先合并到已有 settings.json，保留 pi 写入的
  # lastChangelogVersion 等运行时键。
  mergeSettings = pkgs.writeShellScript "pi-settings-merge" ''
    set -euo pipefail

    target="$1"
    managed="$2"

    if [ -f "$target" ] && ${pkgs.jq}/bin/jq -e . "$target" >/dev/null 2>&1; then
      ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$target" "$managed" > "$target.tmp"
      mv "$target.tmp" "$target"
      chmod 644 "$target"
    else
      install -m 644 "$managed" "$target"
    fi
  '';
in
{
  sops.secrets."pi/auth.json" = {
    sopsFile = authSecret;
    key = "auth.json";
    path = "${piDir}/auth.json";
    mode = "0600";
  };

  # sops 的 auth.json 需要父目录先存在。
  home.activation.piDir = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
    run install -d -m 700 "$HOME/.pi/agent"
  '';

  home.activation.piConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -m 644 ${modelsFile} "$HOME/.pi/agent/models.json"
    run ${mergeSettings} "$HOME/.pi/agent/settings.json" ${settingsFile}
    run rm -f "$HOME/.pi/agent/modules.json"
  '';
}
