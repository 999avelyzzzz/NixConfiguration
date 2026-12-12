{ lib, pkgs, ... }:

{
  virtualisation.oci-containers.containers."navidrome" = {
    image = "docker.io/deluan/navidrome:latest";
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    environment = {
      "ND_BASEURL" = "";
      "ND_LOGLEVEL" = "info";
      "ND_SCANSCHEDULE" = "1h";
      "ND_SESSIONTIMEOUT" = "24h";
    };
    volumes = [
      "/mnt/Raid/Services/Navidrome/data:/data:rw"
      "/mnt/Raid/Music:/music:rw"
    ];
    ports = [
      "9992:4533/tcp"
    ];
    log-driver = "journald";
    extraOptions = [
      "--network=navidrome_default"
      "--network-alias=navidrome"
      "--userns=keep-id"
    ];
  };

  systemd.services."podman-navidrome" = {
    unitConfig.RequiresMountsFor = [ "/mnt/Raid" ];
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
    };
    after = [
      "podman-network-navidrome_default.service"
    ];
    requires = [
      "podman-network-navidrome_default.service"
    ];
    partOf = [
      "podman-compose-navidrome-root.target"
    ];
    wantedBy = [
      "podman-compose-navidrome-root.target"
    ];
  };

  systemd.services."podman-network-navidrome_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f navidrome_default";
    };
    script = ''
      podman network inspect navidrome_default || podman network create navidrome_default
    '';
    partOf = [ "podman-compose-navidrome-root.target" ];
    wantedBy = [ "podman-compose-navidrome-root.target" ];
  };
}

