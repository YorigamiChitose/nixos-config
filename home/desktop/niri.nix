{ ... }:
{
  # niri 自带的默认配置会 spawn waybar/alacritty，这里显式写一份，只用仓库里
  # 实际安装的程序。桌面壳层固定为 Noctalia（含壁纸、锁屏、通知、启动器、OSD）。
  wayland.windowManager.niri = {
    enable = true;
    enableDefaultConfig = false;

    extraConfig = ''
      input {
          keyboard {
              xkb {
                  layout "us"
              }
              // Acer Swift 的内置键盘把数字键叠在 U/I/O/J/K/L 上（Fn+F12 切换的
              // 小键盘模式），NumLock 一开就变数字键。niri 默认不改 NumLock 状态，
              // 所以这里不写 numlock。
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
          background-color "transparent"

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
      // Noctalia 负责壁纸，niri 只留透明背景和圆角。
      window-rule {
          geometry-corner-radius 20
          clip-to-geometry true
      }

      window-rule {
          match app-id="dev.noctalia.Noctalia"
          open-floating true
          default-column-width { fixed 1080; }
          default-window-height { fixed 920; }
      }

      layer-rule {
          match namespace="^noctalia-wallpaper"
          place-within-backdrop true
      }

      debug {
          honor-xdg-activation-with-invalid-serial
      }

      hotkey-overlay {
          skip-at-startup
      }

      binds {
          Mod+Shift+Slash { show-hotkey-overlay; }

          Mod+Return hotkey-overlay-title="Terminal: kitty" { spawn "kitty"; }
          Mod+D hotkey-overlay-title="Launcher: Noctalia" { spawn-sh "noctalia msg panel-toggle launcher"; }
          Mod+S hotkey-overlay-title="Control Center: Noctalia" { spawn-sh "noctalia msg panel-toggle control-center"; }
          Mod+V hotkey-overlay-title="Clipboard: Noctalia" { spawn-sh "noctalia msg panel-toggle clipboard"; }
          Mod+Shift+Comma hotkey-overlay-title="Settings: Noctalia" { spawn-sh "noctalia msg settings-toggle"; }
          Alt+Tab repeat=false { spawn-sh "noctalia msg window-switcher hold"; }
          Alt+Shift+Tab repeat=false { spawn-sh "noctalia msg window-switcher hold reverse"; }
          Mod+Q { close-window; }
          Mod+O repeat=false { toggle-overview; }
          Super+Alt+L hotkey-overlay-title="Lock: Noctalia" { spawn-sh "noctalia msg session lock"; }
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

          Print     { spawn-sh "noctalia msg screenshot-region"; }
          Ctrl+Print { spawn-sh "noctalia msg screenshot-fullscreen"; }
          Alt+Print  { spawn-sh "noctalia msg screenshot-window"; }

          XF86AudioRaiseVolume allow-when-locked=true { spawn-sh "noctalia msg volume-up"; }
          XF86AudioLowerVolume allow-when-locked=true { spawn-sh "noctalia msg volume-down"; }
          XF86AudioMute        allow-when-locked=true { spawn-sh "noctalia msg volume-mute"; }
          XF86AudioPlay        allow-when-locked=true { spawn-sh "noctalia msg media toggle"; }
          XF86AudioStop        allow-when-locked=true { spawn-sh "noctalia msg media stop"; }
          XF86AudioPrev        allow-when-locked=true { spawn-sh "noctalia msg media previous"; }
          XF86AudioNext        allow-when-locked=true { spawn-sh "noctalia msg media next"; }

          XF86MonBrightnessUp   allow-when-locked=true { spawn-sh "noctalia msg brightness-up"; }
          XF86MonBrightnessDown allow-when-locked=true { spawn-sh "noctalia msg brightness-down"; }
      }
    '';
  };
}
