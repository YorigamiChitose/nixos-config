{
  config,
  lib,
  pkgs,
  ...
}:
{
  sops.secrets."clashix/subscription-url" = {
    sopsFile = ../../../secrets/users/clashix.yaml;
    key = "subscription-url";
    mode = "0400";
  };

  sops.secrets."clashix/controller-secret" = {
    sopsFile = ../../../secrets/users/clashix.yaml;
    key = "controller-secret";
    owner = "yori";
    mode = "0400";
  };

  # gVisor TUN uses userspace routing; keep reverse-path filtering permissive.
  networking.firewall.checkReversePath = "loose";

  # Runtime TUN state lives in tmpfs, so a reboot starts with TUN off.
  systemd.tmpfiles.rules = [
    "d /run/clashix 0755 root root -"
  ];

  programs.clashix = {
    enable = true;

    port = 7891;
    socksPort = 7892;
    mixedPort = 7890;
    controllerPort = 9090;

    allowLan = false;
    mode = "Rule";
    logLevel = "info";

    dashboard = {
      enable = true;
      type = "zashboard";
      port = 8080;
      bindAddress = "127.0.0.1";
    };

    tun = {
      enable = true;
      stack = "gvisor";
      runtimeStateFile = "/run/clashix/tun-enabled";
      toggleService = true;
      safety.enable = false;
      healthCheck.enable = true;
    };

    # sops-backed runtime values; no secret or subscription URL in the store.
    secret = "";
    secretFile = "/run/secrets/clashix/controller-secret";
    subscriptionUrls = [ ];
    subscriptionUrlFile = "/run/secrets/clashix/subscription-url";
  };

  # Fetch the subscription at boot, then follow the upstream daily timer.
  # network-online is only ordered upstream; wait for it before fetching so a
  # boot-time race does not leave the service failed until the next day.
  systemd.services.clashix-update = {
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "30s";
    };
  };

  systemd.timers.clashix-update.timerConfig.OnBootSec = "2min";

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          subject.user == "yori" &&
          (action.lookup("unit") == "clashix-tun-toggle.service" ||
           action.lookup("unit") == "clashix.service") &&
          ["start", "stop", "restart"].indexOf(action.lookup("verb")) !== -1) {
        return polkit.Result.YES;
      }
    });
  '';
}
