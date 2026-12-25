{ pkgs, ... }:
{
  # 系统保底编辑器：nano。
  programs.nano.enable = true;

  environment.systemPackages = with pkgs; [
    curl
    wget
    git
    openssh
    rsync
    nettools
    iproute2
    openssl
    htop
    tmux
    tree
    jq
    unzip
    zip
    file
    less
    which
    procps
    psmisc
  ];
}
