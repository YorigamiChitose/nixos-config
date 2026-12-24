{ lib, pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = [
        (pkgs.fcitx5-rime.override {
          rimeDataPkgs = [ pkgs.rime-ice ];
        })
      ];

      # Niri 支持 Wayland text-input；fcitx5 用 Wayland 前端，纯 Wayland 的
      # GTK/Qt 应用走 text-input 协议。注意本仓库没有设置 GTK_IM_MODULE /
      # QT_IM_MODULE，XWayland 应用只能退到 XIM。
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

      # Tokyo Night 风格的暗色候选框：圆角由 panel.svg / highlight.svg
      # 的 9-slice 提供，字体与颜色由 theme.conf 和 classicui 控制。
      themes.monospace-dark = {
        theme = {
          Metadata = {
            Name = "monospace-dark";
            Version = "1";
            Author = "yori";
            Description = "Monospace dark theme with rounded corners";
            ScaleWithDPI = "True";
          };

          InputPanel = {
            NormalColor = "#c0caf5";
            HighlightCandidateColor = "#7aa2f7";
            HighlightColor = "#c0caf5";
            HighlightBackgroundColor = "#283457";
            PageButtonAlignment = "Last Candidate";
          };

          "InputPanel/TextMargin" = {
            Left = "6";
            Right = "6";
            Top = "6";
            Bottom = "6";
          };

          "InputPanel/ContentMargin" = {
            Left = "4";
            Right = "4";
            Top = "4";
            Bottom = "4";
          };

          "InputPanel/Background" = {
            Image = "panel.svg";
            Color = "#1a1b26";
            BorderColor = "#7aa2f7";
            BorderWidth = "1";
          };

          "InputPanel/Background/Margin" = {
            Left = "12";
            Right = "12";
            Top = "12";
            Bottom = "12";
          };

          "InputPanel/Highlight" = {
            Image = "highlight.svg";
            Color = "#283457";
          };

          "InputPanel/Highlight/Margin" = {
            Left = "10";
            Right = "10";
            Top = "10";
            Bottom = "10";
          };

          Menu = {
            NormalColor = "#c0caf5";
            HighlightCandidateColor = "#7aa2f7";
          };

          "Menu/Background" = {
            Image = "panel.svg";
            Color = "#1a1b26";
            BorderColor = "#7aa2f7";
            BorderWidth = "1";
          };

          "Menu/Background/Margin" = {
            Left = "12";
            Right = "12";
            Top = "12";
            Bottom = "12";
          };

          "Menu/ContentMargin" = {
            Left = "4";
            Right = "4";
            Top = "4";
            Bottom = "4";
          };

          "Menu/TextMargin" = {
            Left = "6";
            Right = "6";
            Top = "6";
            Bottom = "6";
          };

          "Menu/Highlight" = {
            Color = "#283457";
          };

          "Menu/Highlight/Margin" = {
            Left = "6";
            Right = "6";
            Top = "6";
            Bottom = "6";
          };

          "Menu/Separator" = {
            Color = "#414868";
          };
        };

        panelImage = ./fcitx5/panel.svg;
        highlightImage = ./fcitx5/highlight.svg;
      };
    };
  };

  # Fcitx5 的输入法列表和切换提示读取 inputmethod/rime.conf 里的 Name，
  # 上游固定写成 “Rime”，所以切换提示看起来是 Rime ↔ English。
  # 这里只覆盖显示名（唯一名仍是 rime，profile 里的 Name=rime 不变），
  # 让切换提示变成 雾凇拼音 ↔ English。
  xdg.dataFile."fcitx5/inputmethod/rime.conf".text = ''
    [InputMethod]
    Name=雾凇拼音
    Icon=fcitx-rime
    Label=ㄓ
    LangCode=zh
    Addon=rime
    Configurable=True
  '';

  # fcitx5 只在启动时读 inputmethod/rime.conf。记录链接目标，换 generation
  # 时重启一次 fcitx5-daemon，让新的显示名立即生效；链接没变不重启。
  home.activation.fcitx5InputMethodName = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    conf="$HOME/.local/share/fcitx5/inputmethod/rime.conf"
    marker="$HOME/.local/share/fcitx5/.hm-inputmethod-hash"

    if [ -e "$conf" ]; then
      newHash="$(${pkgs.coreutils}/bin/readlink -f "$conf")"
      if [ ! -f "$marker" ] || [ "$(${pkgs.coreutils}/bin/cat "$marker")" != "$newHash" ]; then
        printf '%s\n' "$newHash" > "$marker"

        export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
        if [ -S "$XDG_RUNTIME_DIR/bus" ]; then
          ${pkgs.systemd}/bin/systemctl --user try-restart fcitx5-daemon.service \
            || true
        fi
      fi
    fi
  '';

  # 只使用 rime-ice（雾凇拼音），不再加载 luna_pinyin。
  # rime-ice 的 default.yaml 被上游改名为 rime_ice_suggestion.yaml，
  # 这里通过 __include 引入其默认配置，并只保留 rime_ice 一个方案。
  #
  # 翻页键改用 [ ]：rime-ice 默认把 [ ] 给「以词定字」的 lua_processor，
  # 它排在 key_binder 之前会先吃掉按键，所以同时把以词定字挪到 Control+[ ]。
  # 注意 bindings 的追加要写成嵌套的 `key_binder: bindings/+:`，写成扁平的
  # `key_binder/bindings/+:` 会把 rime-ice 自带的 Tab 光标、减号/等号翻页、
  # Control+Shift+3/4 等绑定整段替换掉。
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

  # rime 通过 DetectModifications 判断要不要重新部署：它取用户目录和共享
  # 目录里最新的 *.yaml mtime，和 user.yaml 里的 var/last_build_time 比较。
  # nix store 里的文件 mtime 恒为 1970-01-01，比 last_build_time 还早，
  # 所以 home-manager 换掉 default.custom.yaml 后 rime 会认为“没变化”，
  # 继续用 build/ 里旧配置编译出来的 default.yaml（旧方案列表），并报
  # "missing input schema"。
  #
  # 这里把 rime 用户目录下 home-manager 托管的 symlink（文件名 + 目标）做
  # hash 记录；变化时删掉：
  #   - build/     旧配置编译出的方案列表和词典，必须丢掉
  #   - user.yaml  last_build_time 归零，下一次启动才会重新检测到变化
  # 然后重启 fcitx5，让它全量重新部署。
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

        export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
        if [ -S "$XDG_RUNTIME_DIR/bus" ]; then
          ${pkgs.systemd}/bin/systemctl --user try-restart fcitx5-daemon.service \
            || true
        fi
      fi
    fi
  '';
}
