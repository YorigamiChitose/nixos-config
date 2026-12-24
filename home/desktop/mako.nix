{ ... }:
{
  services.mako = {
    enable = true;

    settings = {
      anchor = "top-right";
      default-timeout = 5000;
      layer = "overlay";
      margin = 8;
      padding = 8;
      border-size = 1;
      border-radius = 4;
      background-color = "#1a1b26";
      text-color = "#c0caf5";
      border-color = "#7aa2f7";
      font = "Maple Mono NF CN 11";
      icons = true;
      markup = true;
    };
  };
}
