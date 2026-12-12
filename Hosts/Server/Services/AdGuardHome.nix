{ pkgs, lib, ... }:

{
  virtualisation.oci-containers.containers."adguardhome" = {
    image = "docker.io/adguard/adguardhome:latest";
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    volumes = [
      "/mnt/Raid/Services/AdGuardHome/conf:/opt/adguardhome/conf:rw"
      "/mnt/Raid/Services/AdGuardHome/work:/opt/adguardhome/work:rw"
    ];
    # DNS bindato sull'IP della LAN: se l'IP del server cambia (DHCP),
    # il container non parte. Metti un lease statico nel router.
    ports = [
      "192.168.0.5:53:53/tcp"
      "192.168.0.5:53:53/udp"
      "9990:1000/tcp"
    ];
    log-driver = "journald";
    extraOptions = [
      "--network=adguardhome_default"
      "--network-alias=adguard"
      "--userns=keep-id"
      # AdGuard wants 0700 dirs and 0600 files in work/data. Without this
      # umask it creates 0755 and logs "permcheck: warning" at every start.
      "--umask=0077"
    ];
  };

  systemd.services."podman-adguardhome" = {
    # i volumi stanno su /mnt/Raid: senza questo, se il disco tarda, il
    # container parte con cartelle vuote sul disco di sistema
    unitConfig.RequiresMountsFor = [ "/mnt/Raid" ];
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
    };
    after = [
      "podman-network-adguardhome_default.service"
    ];
    requires = [
      "podman-network-adguardhome_default.service"
    ];
    partOf = [
      "podman-compose-adguardhome-root.target"
    ];
    wantedBy = [
      "podman-compose-adguardhome-root.target"
    ];
  };

  systemd.services."podman-network-adguardhome_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f adguardhome_default";
    };
    script = ''
      podman network inspect adguardhome_default || podman network create adguardhome_default
    '';
    partOf = [ "podman-compose-adguardhome-root.target" ];
    wantedBy = [ "podman-compose-adguardhome-root.target" ];
  };
}

