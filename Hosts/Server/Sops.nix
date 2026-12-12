{ config, ... }:

{
  # Secrets are installed by sops-install-secrets.service (not by the
  # activation script), because deemix, vaultwarden, cloudflared and immich
  # all declare "requires = [ sops-install-secrets.service ]".
  sops.useSystemdActivation = true;

  sops.defaultSopsFile = ./secrets.yaml;
  sops.age.keyFile = "/mnt/Raid/Services/Secret's Key/key.txt";

  sops.secrets = {
    tailscale_authkey = { };
    immich_db_password = { };
    vaultwarden_admin_token = { };
    cloudflared_token = { };
    deemix_arl = { };
  };

  # Templates render into /run/secrets/rendered/<name> (root, 0400) and stay
  # there: root-owned files, no dependency on a directory that a user or
  # a service creates later. Each unit copies the file it needs.
  # restartUnits restarts a unit when its rendered file changes.

  sops.templates."vaultwarden.env" = {
    content = "ADMIN_TOKEN=${config.sops.placeholder.vaultwarden_admin_token}";
    mode = "0400";
    restartUnits = [ "podman-vaultwarden.service" ];
  };

  sops.templates."immich.env" = {
    content = ''
      DB_PASSWORD=${config.sops.placeholder.immich_db_password}
      POSTGRES_PASSWORD=${config.sops.placeholder.immich_db_password}
    '';
    mode = "0400";
    restartUnits = [
      "podman-immich-postgres.service"
      "podman-immich-server.service"
    ];
  };

  sops.templates."cloudflared.env" = {
    content = "TUNNEL_TOKEN=${config.sops.placeholder.cloudflared_token}";
    mode = "0400";
    restartUnits = [ "podman-cloudflared.service" ];
  };

  # Deemix reads login.json from its data dir. The file is installed there
  # as root by deemix.service (see Services/Deemix.nix).
  sops.templates."deemix-login.json" = {
    content = builtins.toJSON { arl = config.sops.placeholder.deemix_arl; };
    mode = "0400";
    restartUnits = [ "deemix.service" ];
  };
}
