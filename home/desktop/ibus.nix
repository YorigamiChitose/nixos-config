{
  config,
  lib,
  pkgs,
  ...
}:
let
  # 和 modules/desktop/ibus.nix 里相同的引擎，用来拿到带 rime 组件的
  # ibus-ui-gtk3 / ibus-daemon。
  ibus = pkgs.ibus-with-plugins.override {
    plugins = [
      (pkgs.ibus-engines.rime.override {
        rimeDataPkgs = [ pkgs.rime-ice ];
      })
    ];
  };
in
{
  # 临时试用 IBus + Rime：rime 的用户目录是 ~/.config/ibus/rime
  # （ibus-rime 写死的路径）。想回到 fcitx5 时把本文件从
  # home/desktop/default.nix 的 imports 里注释掉，并恢复 ./fcitx5.nix。
  #
  # 只使用 rime-ice（雾凇拼音）：rime-ice 的 default.yaml 被上游改名为
  # rime_ice_suggestion.yaml，这里通过 __include 引入其默认配置，并只
  # 保留 rime_ice 一个方案。
  #
  # 翻页键改用 [ ]：rime-ice 默认把 [ ] 给「以词定字」的 lua_processor，
  # 它排在 key_binder 之前会先吃掉按键，所以同时把以词定字挪到
  # Control+[ ]。bindings 的追加要写成嵌套的 `key_binder: bindings/+:`，
  # 写成扁平的 `key_binder/bindings/+:` 会把 rime-ice 自带的 Tab 光标、
  # 减号/等号翻页等绑定整段替换掉。
  xdg.configFile."ibus/rime/default.custom.yaml" = {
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

  # 用 dconf 预设引擎列表，免得每次登录都去 ibus-setup 里手动添加 rime。
  # 中文/英文切换见下面的 ibus-engine-toggle：纯 Wayland 下 ibus 自己
  # 抓不到全局热键（Super+space / Ctrl+space 只对 XWayland 生效），
  # 所以要由合成器把按键转给它。
  dconf.settings = {
    "desktop/ibus/general" = {
      preload-engines = [
        "xkb:us::eng"
        "rime"
      ];
      engines-order = [
        "xkb:us::eng"
        "rime"
      ];
      use-system-keyboard-layout = true;
    };
  };

  # 纯 Wayland 下只有 `ibus-ui-gtk3 --enable-wayland-im` 这种启动方式
  # 才会注册 input-method-v2：kitty/GTK4/Qt6 这类走 text-input 协议的
  # 应用，按键由合成器转给这个进程，候选框再用 input_popup_surface
  # 贴到光标处。普通的 `ibus-daemon --xim` 只能服务 XIM 和 IM module
  # 应用，kitty 里等于完全没输入法。
  #
  # NixOS 的 ibus 模块会在 /etc/xdg/autostart 里放一条普通 daemon 自启
  # 项，会和我们抢；用户目录优先级更高，用同名 Hidden=true 条目屏蔽掉。
  xdg.configFile."autostart/ibus-daemon.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=IBus
    Hidden=true
  '';

  systemd.user.services.ibus-wayland = {
    Unit = {
      Description = "IBus Wayland input method";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${ibus}/libexec/ibus-ui-gtk3 --enable-wayland-im --exec-daemon --daemon-args \"--xim --panel disable\"";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # niri 里绑到 Mod+Space（见 home/desktop/niri.nix）。没有面板指示器，
  # 切换时顺便用 mako 弹一条通知，方便确认当前是中文还是英文。
  home.packages = [
    (pkgs.writeShellApplication {
      name = "ibus-engine-toggle";
      runtimeInputs = [
        pkgs.ibus
        pkgs.libnotify
      ];
      text = ''
        case "$(ibus engine)" in
          rime)
            ibus engine xkb:us::eng
            notify-send -a ibus -t 800 "IME: English"
            ;;
          *)
            ibus engine rime
            notify-send -a ibus -t 800 "IME: 中文 (rime-ice)"
            ;;
        esac
      '';
    })
  ];

  # rime 只按文件 mtime 判断是否需要重新部署，而 nix store 里的文件 mtime
  # 恒为 1970-01-01，比上一次部署时间更早，所以 home-manager 换掉配置后
  # rime 不会重新部署，会继续跑旧方案并报 "missing input schema"。
  #
  # 这里把 rime 用户目录下所有 home-manager 托管的 symlink（文件名 + 目标）
  # 做 hash 记录，变化时删掉按旧配置编译的 build/ 和旧方案残留，然后重启
  # ibus-wayland（含 daemon）让它全量重新部署（未登录桌面时服务没在跑，
  # 跳过即可，下次启动引擎时自然会重新部署）。
  home.activation.rimeIbusRedeploy = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rimeDir="${config.xdg.configHome}/ibus/rime"
    marker="$rimeDir/.hm-config-hash"

    if [ -d "$rimeDir" ]; then
      newHash="$(${pkgs.findutils}/bin/find "$rimeDir" -maxdepth 1 -type l \
        -printf '%f -> %l\n' | ${pkgs.coreutils}/bin/sort \
        | ${pkgs.coreutils}/bin/sha256sum | ${pkgs.coreutils}/bin/cut -d' ' -f1)"

      if [ ! -f "$marker" ] || [ "$(${pkgs.coreutils}/bin/cat "$marker")" != "$newHash" ]; then
        ${pkgs.coreutils}/bin/rm -rf "$rimeDir/build" "$rimeDir/user.yaml" "$rimeDir/sync"
        printf '%s\n' "$newHash" > "$marker"

        export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
        ${pkgs.systemd}/bin/systemctl --user try-restart ibus-wayland.service || true
      fi
    fi
  '';
}
