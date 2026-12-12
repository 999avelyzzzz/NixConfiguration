{ config, pkgs, lib, ... }:

{
  virtualisation.oci-containers.containers."vaultwarden" = {
    image = "docker.io/vaultwarden/server:latest";
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    environment = {
      "DOMAIN" = "https://vault.dehomelab.org";
      "INVITATIONS_ALLOWED" = "false";
      "SHOW_PASSWORD_HINT" = "false";
      # Con le iscrizioni chiuse e nessun utente nel DB non si puo' creare
      # il primo account. Crea il tuo account, poi rimetti "false".
      "SIGNUPS_ALLOWED" = "true";
    };
    environmentFiles = [ config.sops.templates."vaultwarden.env".path ];
    volumes = [
      "/mnt/Raid/Services/VaultWarden/data:/data:rw"
    ];
    ports = [
      "9993:80/tcp"
    ];
    log-driver = "journald";
    extraOptions = [
      "--network=vaultwarden_default"
      "--network-alias=vaultwarden"
      "--userns=keep-id"
    ];
  };

  systemd.services."podman-vaultwarden" = {
    after = [
      "sops-install-secrets.service"
      "podman-network-vaultwarden_default.service"
    ];
    requires = [
      "sops-install-secrets.service"
      "podman-network-vaultwarden_default.service"
    ];
    unitConfig.RequiresMountsFor = [ "/mnt/Raid" ];
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
    };
    partOf = [
      "podman-compose-vaultwarden-root.target"
    ];
    wantedBy = [
      "podman-compose-vaultwarden-root.target"
    ];
  };

  systemd.services."podman-network-vaultwarden_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f vaultwarden_default";
    };
    script = ''
      podman network inspect vaultwarden_default || podman network create vaultwarden_default
    '';
    partOf = [ "podman-compose-vaultwarden-root.target" ];
    wantedBy = [ "podman-compose-vaultwarden-root.target" ];
  };
}

