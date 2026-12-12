{ ... }:
{
  imports = [
    ./apps.nix
    # 临时试用 ibus，要回到 fcitx5 就换回来：
    # ./fcitx5.nix
    ./ibus.nix
    ./fuzzel.nix
    ./kitty.nix
    ./mako.nix
    ./niri.nix
    ./waybar.nix
  ];
}
