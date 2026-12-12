{ ... }:
{
  # niri 的默认配置会 spawn waybar/alacritty 等，这里写一份明确的配置，
  # 只用仓库里实际安装的程序。图标/配色沿用 nhx 的 Tokyo Night。
  wayland.windowManager.niri = {
    enable = true;
    enableDefaultConfig = false;

    extraConfig = ''
      input {
          keyboard {
              xkb {
                  layout "us"
              }
              numlock
          }

          touchpad {
              tap
              natural-scroll
          }

          mouse {
              accel-speed 0.2
          }
      }

      layout {
          gaps 8
          center-focused-column "never"

          preset-column-widths {
              proportion 0.33333
              proportion 0.5
              proportion 0.66667
          }

          default-column-width { proportion 0.5; }

          focus-ring {
              width 2
              active-color "#7aa2f7"
              inactive-color "#414868"
          }

          border {
              off
          }
      }

      prefer-no-csd
      screenshot-path "~/Pictures/Screenshots/%Y-%m-%d %H-%M-%S.png"

      spawn-at-startup "swaybg" "-c" "#1a1b26"

      hotkey-overlay {
          skip-at-startup
      }

      binds {
          Mod+Shift+Slash { show-hotkey-overlay; }

          // 输入法中/英切换：纯 Wayland 下 ibus 抓不到全局热键，
          // 由 niri 转发给 ibus-engine-toggle（见 home/desktop/ibus.nix）。
          // 想换回 Ctrl+Space 就把 Mod 改成 Ctrl+Space，或者直接执行
          // `ibus engine rime` / `ibus engine xkb:us::eng`。
          Mod+Space hotkey-overlay-title="Input method: toggle" { spawn "ibus-engine-toggle"; }

          Mod+Return hotkey-overlay-title="Terminal: kitty" { spawn "kitty"; }
          Mod+D hotkey-overlay-title="Launcher: fuzzel" { spawn "fuzzel"; }
          Mod+Q { close-window; }
          Super+Alt+L hotkey-overlay-title="Lock: swaylock" { spawn "swaylock"; }
          Mod+Shift+E { quit; }
          Mod+Shift+P { power-off-monitors; }

          Mod+Left  { focus-column-left; }
          Mod+Right { focus-column-right; }
          Mod+Up    { focus-window-up; }
          Mod+Down  { focus-window-down; }
          Mod+H     { focus-column-left; }
          Mod+L     { focus-column-right; }
          Mod+J     { focus-window-down; }
          Mod+K     { focus-window-up; }

          Mod+Ctrl+Left  { move-column-left; }
          Mod+Ctrl+Right { move-column-right; }
          Mod+Ctrl+Up    { move-window-up; }
          Mod+Ctrl+Down  { move-window-down; }
          Mod+Ctrl+H     { move-column-left; }
          Mod+Ctrl+L     { move-column-right; }
          Mod+Ctrl+J     { move-window-down; }
          Mod+Ctrl+K     { move-window-up; }

          Mod+1 { focus-workspace 1; }
          Mod+2 { focus-workspace 2; }
          Mod+3 { focus-workspace 3; }
          Mod+4 { focus-workspace 4; }
          Mod+5 { focus-workspace 5; }
          Mod+6 { focus-workspace 6; }
          Mod+7 { focus-workspace 7; }
          Mod+8 { focus-workspace 8; }
          Mod+9 { focus-workspace 9; }

          Mod+Ctrl+1 { move-column-to-workspace 1; }
          Mod+Ctrl+2 { move-column-to-workspace 2; }
          Mod+Ctrl+3 { move-column-to-workspace 3; }
          Mod+Ctrl+4 { move-column-to-workspace 4; }
          Mod+Ctrl+5 { move-column-to-workspace 5; }
          Mod+Ctrl+6 { move-column-to-workspace 6; }
          Mod+Ctrl+7 { move-column-to-workspace 7; }
          Mod+Ctrl+8 { move-column-to-workspace 8; }
          Mod+Ctrl+9 { move-column-to-workspace 9; }

          Mod+Page_Down { focus-workspace-down; }
          Mod+Page_Up   { focus-workspace-up; }
          Mod+Shift+Page_Down { move-workspace-down; }
          Mod+Shift+Page_Up   { move-workspace-up; }

          Mod+R { switch-preset-column-width; }
          Mod+Shift+R { switch-preset-column-width-back; }
          Mod+F { maximize-column; }
          Mod+Shift+F { fullscreen-window; }
          Mod+C { center-column; }
          Mod+Minus { set-column-width "-10%"; }
          Mod+Equal { set-column-width "+10%"; }
          Mod+Comma { consume-window-into-column; }
          Mod+Period { expel-window-from-column; }
          Mod+BracketLeft { consume-or-expel-window-left; }
          Mod+BracketRight { consume-or-expel-window-right; }

          Print { screenshot; }
          Ctrl+Print { screenshot-screen; }
          Alt+Print { screenshot-window; }

          XF86AudioRaiseVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0"; }
          XF86AudioLowerVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-"; }
          XF86AudioMute        allow-when-locked=true { spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; }
          XF86AudioPlay        allow-when-locked=true { spawn-sh "playerctl play-pause"; }
          XF86AudioStop        allow-when-locked=true { spawn-sh "playerctl stop"; }
          XF86AudioPrev        allow-when-locked=true { spawn-sh "playerctl previous"; }
          XF86AudioNext        allow-when-locked=true { spawn-sh "playerctl next"; }
      }
    '';
  };
}
