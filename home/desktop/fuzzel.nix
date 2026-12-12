{ ... }:
{
  programs.fuzzel = {
    enable = true;

    settings = {
      main = {
        terminal = "kitty";
        font = "Maple Mono NF CN:size=11";
        width = 40;
        lines = 12;
        prompt = "> ";
      };

      colors = {
        background = "1a1b26ff";
        text = "c0caf5ff";
        match = "7aa2f7ff";
        selection = "283457ff";
        selection-match = "7aa2f7ff";
        border = "7aa2f7ff";
      };

      border = {
        width = 1;
        radius = 4;
      };
    };
  };
}
