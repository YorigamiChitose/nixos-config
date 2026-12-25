{ lib, pkgs, ... }:
let
  # 重启 fcitx5-daemon 让新配置生效；没有用户总线时（纯 TTY 激活）直接跳过。
  restartFcitx5 = pkgs.writeShellApplication {
    name = "fcitx5-restart";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.systemd
    ];
    text = ''
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      if [ -S "$XDG_RUNTIME_DIR/bus" ]; then
        systemctl --user try-restart fcitx5-daemon.service || true
      fi
    '';
  };
in
{
  imports = [ ./fcitx5/theme.nix ];

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = [
        (pkgs.fcitx5-rime.override {
          rimeDataPkgs = [ pkgs.rime-ice ];
        })
      ];

      # niri 支持 Wayland text-input，纯 Wayland 的 GTK/Qt 应用走该协议。
      # 本仓库没有设置 GTK_IM_MODULE / QT_IM_MODULE，XWayland 应用只能退到 XIM。
      waylandFrontend = true;

      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "rime";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "rime";
        };

        addons.classicui.globalSection = {
          Font = "Maple Mono NF CN 11";
          MenuFont = "Maple Mono NF CN 11";
          TrayFont = "Maple Mono NF CN Bold 10";

          Theme = "monospace-dark";
          DarkTheme = "monospace-dark";
          UseDarkTheme = "False";

          "Vertical Candidate List" = "False";
          PreferTextIcon = "False";
        };
      };
    };
  };

  # 输入法列表和切换提示读 inputmethod/rime.conf 的 Name，上游固定是 "Rime"。
  # 这里只改显示名（唯一名仍是 rime），切换提示变成 雾凇拼音 ↔ English。
  xdg.dataFile."fcitx5/inputmethod/rime.conf".text = ''
    [InputMethod]
    Name=雾凇拼音
    Icon=fcitx-rime
    Label=ㄓ
    LangCode=zh
    Addon=rime
    Configurable=True
  '';

  # fcitx5 只在启动时读这个文件，换 generation 后按链接目标变化重启一次。
  home.activation.fcitx5InputMethodName = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    conf="$HOME/.local/share/fcitx5/inputmethod/rime.conf"
    marker="$HOME/.local/share/fcitx5/.hm-inputmethod-hash"

    if [ -e "$conf" ]; then
      newHash="$(${pkgs.coreutils}/bin/readlink -f "$conf")"
      if [ ! -f "$marker" ] || [ "$(${pkgs.coreutils}/bin/cat "$marker")" != "$newHash" ]; then
        printf '%s\n' "$newHash" > "$marker"
        ${lib.getExe restartFcitx5} || true
      fi
    fi
  '';

  # 只用 rime-ice（雾凇拼音）：其中 default.yaml 上游改名为 rime_ice_suggestion.yaml，
  # 这里用 __include 引入后只保留 rime_ice 一个方案。
  #
  # 翻页键改用 [ ]：rime-ice 把 [ ] 给了「以词定字」的 lua_processor，它排在
  # key_binder 之前会先吃掉按键，所以以词定字改到 Control+[ ]。
  # bindings 必须写成嵌套的 `key_binder: bindings/+:`；扁平的
  # `key_binder/bindings/+:` 会整段替换掉 rime-ice 自带的 Tab 光标、减号/等号
  # 翻页、Control+Shift+3/4 等绑定。
  xdg.dataFile."fcitx5/rime/default.custom.yaml" = {
    force = true;
    text = ''
      patch:
        __include: rime_ice_suggestion:/
        schema_list:
          - schema: rime_ice

        key_binder:
          select_first_character: "Control+bracketleft"
          select_last_character: "Control+bracketright"
          bindings/+:
            - { when: has_menu, accept: bracketleft, send: Page_Up }
            - { when: has_menu, accept: bracketright, send: Page_Down }
    '';
  };

  # rime 用 DetectModifications 判断要不要重新部署：比较用户/共享目录里最新
  # *.yaml 的 mtime 与 user.yaml 的 last_build_time。nix store 的 mtime 恒为
  # 1970-01-01，home-manager 换掉 default.custom.yaml 后 rime 会认为没变化，
  # 于是继续用 build/ 里的旧方案列表并报 "missing input schema"。
  #
  # 这里对 rime 用户目录下 home-manager 托管的 symlink 做 hash 记录，变化时删掉
  # build/ 与 user.yaml 再重启 fcitx5，触发全量重新部署。
  home.activation.rimeRedeploy = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rimeDir="$HOME/.local/share/fcitx5/rime"
    marker="$rimeDir/.hm-config-hash"

    if [ -d "$rimeDir" ]; then
      newHash="$(${pkgs.findutils}/bin/find "$rimeDir" -maxdepth 1 -type l \
        -printf '%f -> %l\n' | ${pkgs.coreutils}/bin/sort \
        | ${pkgs.coreutils}/bin/sha256sum | ${pkgs.coreutils}/bin/cut -d' ' -f1)"

      if [ ! -f "$marker" ] || [ "$(${pkgs.coreutils}/bin/cat "$marker")" != "$newHash" ]; then
        ${pkgs.coreutils}/bin/rm -rf "$rimeDir/build" "$rimeDir/user.yaml"
        printf '%s\n' "$newHash" > "$marker"
        ${lib.getExe restartFcitx5} || true
      fi
    fi
  '';
}
