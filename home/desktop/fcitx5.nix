{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      addons = with pkgs; [ fcitx5-rime ];

      # Niri 支持 Wayland text-input；fcitx5 用 Wayland 前端，GTK 应用
      # 仍由 Home Manager 写入 gtk-im-module=fcitx。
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
            Author = "nori";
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

  # Rime 默认 luna_pinyin 的 zh_hant/zh_hans 没有 reset，默认落在繁体。
  # 这里把第二项 zh_hans 设为默认，仍然保留切换能力。
  xdg.dataFile."fcitx5/rime/luna_pinyin.custom.yaml".text = ''
    patch:
      switches:
        - name: ascii_mode
          reset: 0
          states: [ 中文, 西文 ]
          abbrev: [ 中, Ａ ]
        - name: full_shape
          states: [ 半角, 全角 ]
        - options:
            - zh_hant
            - zh_hans
            - zh_hant_hk
            - zh_hant_tw
          states:
            - 傳統漢字
            - 简化字
            - 香港字形
            - 臺灣字形
          abbrev: [ 漢, 简, 港, 臺 ]
          reset: 1
        - name: ascii_punct
          states: [ 。，, ．， ]
  '';
}
