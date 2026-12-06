{ ... }:
{
  programs.fish = {
    enable = true;

    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
    };

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';
  };
}
