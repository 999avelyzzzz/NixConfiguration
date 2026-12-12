{ config, lib, pkgs, ... }:

{
  virtualisation.oci-containers.containers."cloudflared" = {
    image = "docker.io/cloudflare/cloudflared:latest";
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    cmd = [ "tunnel" "run" ];
    environmentFiles = [ config.sops.templates."cloudflared.env".path ];
    log-driver = "journald";
    extraOptions = [
      # cloudflared runs as uid 65532 and wants ICMP sockets for its proxy.
      # ping_group_range is per network namespace, so it must be set inside
      # the container. Without it: "ICMP proxy feature is disabled".
      "--sysctl=net.ipv4.ping_group_range=0 2147483647"
      "--dns=192.168.0.5"
      "--dns-opt=ndots:1"
      "--dns-opt=timeout:2"
      "--dns-opt=attempts:2"
      "--add-host=proxy.avelyz:192.168.0.5"
    ];
  };

  systemd.services."podman-cloudflared" = {
    after = [ "sops-install-secrets.service" ];
    requires = [ "sops-install-secrets.service" ];
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
    };
    partOf = [
      "podman-compose-cloudflared-root.target"
    ];
    wantedBy = [
      "podman-compose-cloudflared-root.target"
    ];
  };
}
