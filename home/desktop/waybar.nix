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

    style = builtins.readFile ./waybar/style.css;
  };
}
