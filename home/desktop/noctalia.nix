{ pkgs, ... }:
{
  # 头像作为真实文件进仓库，由 Home Manager 链接到 ~/Pictures/avatar.png。
  home.file."Pictures/avatar.png".source = ./noctalia/avatar.png;

  # 桌面统一 shell：bar、launcher、通知、锁屏、壁纸、OSD、剪贴板、控制中心、
  # 空闲动作和截图全部由 Noctalia 接管。niri 只负责窗口管理与布局。
  programs.noctalia = {
    enable = true;
    # nixpkgs-unstable 已提供同版本 noctalia，直接用缓存，不跟随模块重建。
    package = pkgs.unstable.noctalia;
    systemd.enable = true;

    settings = {
      shell = {
        lang = "zh-Hans";
        font_family = "Maple Mono NF CN";
        time_format = "{:%H:%M}";
        date_format = "%Y-%m-%d %A";
        avatar_path = "~/Pictures/avatar.png";
        # service 模式下由 Noctalia 用 systemd-run 启动应用，shell 重启不杀应用。
        launch_apps_as_systemd_services = true;
        clipboard_enabled = true;
        # 激活剪贴板条目时统一发 Ctrl+V，不再按文本/图片区分。
        clipboard_auto_paste = "ctrl_v";

        # fcitx5 通过 tray 把当前输入法暴露给 keyboard_layout 与 OSD。
        keyboard_layout.custom_labels = {
          "English (US)" = "EN";
          "Keyboard - English (US)" = "EN";
          "Rime" = "中";
          "雾凇拼音" = "中";
        };

        screenshot = {
          save_to_file = true;
          directory = "~/Pictures/Screenshots";
          filename_pattern = "%Y-%m-%d %H-%M-%S";
          format = "png";
          copy_to_clipboard = true;
          freeze_screen = true;
        };
      };

      theme = {
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-tonal-spot";
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        # 之前下载的 29 张壁纸解压到这里，可由壁纸面板选择。
        directory = "~/Pictures/Wallpapers";
        default.path = "~/Pictures/Wallpapers/emorimiku.png";
      };

      notification = {
        enable_daemon = true;
        offset_x = 20;
        offset_y = 8;
      };

      osd = {
        position = "top_right";
        offset_x = 20;
        offset_y = 8;
      };

      lockscreen = {
        enabled = true;
        lock_before_suspend = true;
      };

      # 替代 swayidle：锁屏、关屏、挂起都由 Noctalia 的空闲服务处理。
      idle = {
        pre_action_fade_seconds = 2.0;
        behavior_order = [
          "lock"
          "screen-off"
          "suspend"
        ];
        behavior = {
          lock = {
            timeout = 600;
            action = "lock";
            enabled = true;
          };
          "screen-off" = {
            timeout = 660;
            action = "screen_off";
            enabled = true;
          };
          suspend = {
            timeout = 1800;
            action = "lock_and_suspend";
            enabled = true;
          };
        };
      };

      bar = {
        order = [ "main" ];
        main = {
          position = "top";
          thickness = 34;
          margin_edge = 6;
          margin_ends = 8;
          padding = 10;
          widget_spacing = 6;
          radius = 14;
          background_opacity = 0.96;
          border = "primary";
          border_width = 1.0;
          # 每个 widget 各自一个圆角胶囊，组件之间更容易区分。
          capsule = true;
          capsule_fill = "surface_container";
          capsule_opacity = 0.9;
          capsule_radius = 8.0;
          capsule_padding = 8.0;
          capsule_border = "outline_variant";
          capsule_border_width = 1.0;

          start = [
            "launcher"
            "wallpaper"
            "workspaces"
            "active_window"
          ];
          center = [ "clock" ];
          end = [
            "clashix"
            "keyboard_layout"
            "sysmon_cpu"
            "sysmon_mem"
            "tray"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "control-center"
            "session"
          ];
        };
      };

      widget = {
        active_window = {
          max_length = 220;
          title_scroll = "on_hover";
        };

        keyboard_layout = {
          display = "short";
          show_glyph = true;
          show_label = true;
        };

        # 原 waybar 的 CPU / MEM。两个独立实例，按系统监视器采样间隔刷新。
        sysmon_cpu = {
          type = "sysmon";
          stat = "cpu_usage";
          visualization = "none";
          label_min_width = 44;
        };

        sysmon_mem = {
          type = "sysmon";
          stat = "ram_pct";
          visualization = "none";
          label_min_width = 44;
        };

        tray = {
          drawer = true;
          drawer_columns = 3;
          drawer_item_size = 20;
        };

        network = {
          show_label = false;
          vpn_status = "hidden";
        };
      };
    };
  };
}
