{ ... }:
{
  programs.kitty = {
    enable = true;
    themeFile = "tokyo_night_night";

    settings = {
      font_family = "Maple Mono NF CN";
      font_size = 11;
      cursor_shape = "beam";
      window_padding_width = 8;
      background_opacity = "0.95";
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      copy_on_select = true;
      scrollback_lines = 10000;
    };
  };

  home.sessionVariables.TERMINAL = "kitty";
}
