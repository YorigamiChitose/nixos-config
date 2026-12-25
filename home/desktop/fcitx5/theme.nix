{ ... }:
{
  # Tokyo Night 风格候选框：圆角由 panel.svg / highlight.svg 的 9-slice 提供，
  # 字体与颜色由 classicui 与 theme.conf 控制。
  i18n.inputMethod.fcitx5.themes.monospace-dark = {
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

    panelImage = ./panel.svg;
    highlightImage = ./highlight.svg;
  };
}
