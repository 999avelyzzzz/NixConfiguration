{ lib, pkgs, ... }:

{
  virtualisation.oci-containers.containers."nginxproxymanager" = {
    image = "docker.io/jc21/nginx-proxy-manager:latest";
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    environment = {
      "NPM_CHOWN" = "0";
      "PGID" = "0";
      "PUID" = "0";
    };
    volumes = [
      "/mnt/Raid/Services/NPM/data:/data:rw"
      "/mnt/Raid/Services/NPM/letsencrypt:/etc/letsencrypt:rw"
    ];
    ports = [
      "80:80/tcp"
      "443:443/tcp"
      "9991:81/tcp"
    ];
    extraOptions = [
      "--network=npm_default"
      "--network-alias=app"
      "--userns=keep-id"
    ];
  };

  systemd.services."podman-nginxproxymanager" = {
    unitConfig.RequiresMountsFor = [ "/mnt/Raid" ];
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
    };
    after = [
      "podman-network-npm_default.service"
    ];
    requires = [
      "podman-network-npm_default.service"
    ];
    partOf = [
      "podman-compose-npm-root.target"
    ];
    wantedBy = [
      "podman-compose-npm-root.target"
    ];
  };

  systemd.services."podman-network-npm_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f npm_default";
    };
    script = ''
      podman network inspect npm_default || podman network create npm_default
    '';
    partOf = [ "podman-compose-npm-root.target" ];
    wantedBy = [ "podman-compose-npm-root.target" ];
  };
}
