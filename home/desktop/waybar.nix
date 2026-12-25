{ ... }:
{
  programs.waybar = {
    enable = true;

    # 由 systemd user service 随 graphical-session.target 启动，不依赖
    # niri 配置里的 spawn-at-startup。
    systemd = {
      enable = true;
      targets = [ "graphical-session.target" ];
    };

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 34;
      spacing = 6;

      # 浮动条：四周留白 + 圆角，和 #1a1b26 的壁纸背景区分开。
      margin-top = 6;
      margin-left = 8;
      margin-right = 8;

      modules-left = [
        "niri/workspaces"
        "niri/window"
      ];
      modules-center = [ "clock" ];
      modules-right = [
        "custom/clashix"
        "custom/ime"
        "pulseaudio"
        "network"
        "cpu"
        "memory"
        "battery"
        "tray"
      ];

      "niri/workspaces" = {
        format = "{index}";
        tooltip = false;
      };

      "niri/window" = {
        format = "🪟 {title}";
        max-length = 50;
        tooltip = false;
      };

      clock = {
        format = "🕐 {:%H:%M}";
        format-alt = "📅 {:%m-%d %a}";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
        calendar = {
          mode = "month";
          mode-mon-col = 3;
          weeks-pos = "right";
          on-scroll = 1;
          format = {
            months = "<span color='#7aa2f7'><b>{}</b></span>";
            days = "<span color='#c0caf5'>{}</span>";
            weeks = "<span color='#565f89'><b>W{}</b></span>";
            weekdays = "<span color='#7dcfff'><b>{}</b></span>";
            today = "<span color='#9ece6a'><b><u>{}</u></b></span>";
          };
        };
      };

      # fcitx5-remote: 0=关闭 1=英文 2=中文。点一下切换。
      "custom/ime" = {
        exec = "fcitx5-remote | sed 's/^2$/中/; s/^1$/EN/; s/^0$/关/'";
        format = "⌨️ {text}";
        interval = 1;
        tooltip = false;
        on-click = "fcitx5-remote -t";
      };

      pulseaudio = {
        format = "🔊 {volume}%";
        format-muted = "🔇 muted";
        scroll-step = 5;
        on-click = "pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      network = {
        format-wifi = "📶 {essid}";
        format-ethernet = "🔌 LAN";
        format-disconnected = "🚫 offline";
        tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}/{cidr}";
        tooltip-format-ethernet = "{ifname}\n{ipaddr}/{cidr}";
        tooltip-format-disconnected = "disconnected";
        on-click = "kitty nmtui";
      };

      cpu = {
        format = "⚙️ CPU {usage}%";
        interval = 3;
        tooltip = false;
      };

      memory = {
        format = "🧠 MEM {percentage}%";
        tooltip-format = "{used:0.1f}G / {total:0.1f}G";
        interval = 5;
      };

      # 笔记本电池；插电时显示 AC，低电量自动变色。
      battery = {
        states = {
          warning = 30;
          critical = 15;
        };
        format = "🔋 BAT {capacity}%";
        format-charging = "🔌 CHG {capacity}%";
        format-plugged = "🔌 AC {capacity}%";
        tooltip-format = "{timeTo} · {power}W";
        interval = 30;
      };

      tray = {
        spacing = 8;
        icon-size = 16;
      };
    };

    style = ''
      * {
        font-family: "Maple Mono NF CN", "Noto Color Emoji";
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: rgba(31, 35, 53, 0.96);
        color: #c0caf5;
        border: 1px solid rgba(122, 162, 247, 0.35);
        border-radius: 14px;
      }

      .modules-left,
      .modules-center,
      .modules-right {
        padding: 0 6px;
      }

      #workspaces button {
        padding: 0 9px;
        margin: 5px 2px;
        min-width: 18px;
        border-radius: 8px;
        background: #292e42;
        color: #565f89;
      }

      #workspaces button:hover {
        background: #3b4261;
        color: #c0caf5;
      }

      #workspaces button.active {
        background: #7aa2f7;
        color: #1a1b26;
        font-weight: bold;
      }

      #workspaces button.urgent {
        background: #f7768e;
        color: #1a1b26;
      }

      #window {
        margin: 5px 4px;
        padding: 0 10px;
        border-radius: 8px;
        background: #292e42;
        color: #a9b1d6;
      }

      #clock,
      #custom-ime,
      #pulseaudio,
      #network,
      #cpu,
      #memory,
      #battery,
      #tray {
        margin: 5px 2px;
        padding: 0 10px;
        border-radius: 8px;
        background: #292e42;
        color: #c0caf5;
      }

      #clock {
        color: #7dcfff;
      }

      #custom-ime {
        color: #9ece6a;
        font-weight: bold;
      }

      #custom-clashix {
        margin: 5px 2px;
        padding: 0 10px;
        border-radius: 8px;
        background: #292e42;
        color: #c0caf5;
        font-weight: bold;
      }

      #custom-clashix.on {
        color: #9ece6a;
      }

      #custom-clashix.warn {
        color: #e0af68;
      }

      #custom-clashix.off {
        color: #f7768e;
      }

      #pulseaudio:hover,
      #network:hover,
      #cpu:hover,
      #memory:hover,
      #battery:hover {
        background: #3b4261;
      }

      #battery.charging {
        color: #9ece6a;
      }

      #battery.warning:not(.charging) {
        color: #e0af68;
      }

      #battery.critical:not(.charging) {
        color: #f7768e;
      }

      #pulseaudio.muted {
        color: #f7768e;
      }

      #network.disconnected {
        color: #f7768e;
      }

      #cpu.warning,
      #memory.warning {
        color: #e0af68;
      }

      #cpu.critical,
      #memory.critical {
        color: #f7768e;
      }

      tooltip {
        background: #1f2335;
        border: 1px solid #7aa2f7;
        border-radius: 8px;
      }

      tooltip label {
        color: #c0caf5;
      }

      /* tray 右键菜单：菜单/子菜单统一用深色底 + 亮色文字，
         否则 GTK 默认文字在深色背景上几乎看不清。 */
      #tray menu {
        background-color: #1f2335;
        color: #c0caf5;
        border: 1px solid #7aa2f7;
        border-radius: 8px;
        padding: 4px;
      }

      #tray menu menuitem {
        color: #c0caf5;
        padding: 4px 10px;
        border-radius: 4px;
      }

      #tray menu menuitem label {
        color: #c0caf5;
      }

      #tray menu menuitem:hover {
        background-color: #3b4261;
        color: #7aa2f7;
      }

      #tray menu menuitem:hover label {
        color: #7aa2f7;
      }

      #tray menu menuitem:disabled {
        color: #565f89;
      }

      #tray menu menuitem:disabled label {
        color: #565f89;
      }

      #tray menu separator {
        background-color: #3b4261;
        min-height: 1px;
        margin: 4px 6px;
      }

      #tray menu arrow {
        color: #c0caf5;
      }
    '';
  };
}
