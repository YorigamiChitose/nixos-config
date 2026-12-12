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
      height = 30;
      spacing = 4;

      modules-left = [
        "niri/workspaces"
        "niri/window"
      ];
      modules-center = [ "clock" ];
      modules-right = [
        "pulseaudio"
        "network"
        "tray"
      ];

      "niri/workspaces" = {
        format = "{index}";
      };

      "niri/window" = {
        format = "{title}";
        max-length = 60;
      };

      clock = {
        format = "{:%H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };

      pulseaudio = {
        format = "{volume}%";
        format-muted = "muted";
        on-click = "pavucontrol";
      };

      network = {
        format-wifi = "wifi {essid}";
        format-ethernet = "eth";
        format-disconnected = "offline";
        tooltip-format = "{ifname}";
      };

      tray.spacing = 8;
    };

    style = ''
      * {
        font-family: "Maple Mono NF CN";
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: rgba(26, 27, 38, 0.92);
        color: #c0caf5;
      }

      #workspaces button {
        padding: 0 6px;
        color: #565f89;
      }

      #workspaces button.active {
        color: #7aa2f7;
      }

      #clock,
      #pulseaudio,
      #network,
      #tray {
        padding: 0 10px;
      }

      #window {
        padding: 0 10px;
        color: #a9b1d6;
      }
    '';
  };
}
