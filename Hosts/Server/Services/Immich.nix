{ config, pkgs, lib, ... }:

{
  # ---------------------------------------------------------------------------
  # Immich v3.4.2 — server + machine-learning + postgres(vectorchord) + valkey
  #
  # Media  : /mnt/Raid/Gallery/Immich  -> /data
  #          Immich crea e usa qui: library/, upload/, thumbs/, encoded-video/,
  #          profile/, backups/  (tutte le path dei media stanno qui dentro)
  # Servizio: /mnt/Raid/Services/Immich/postgres      (database)
  #           /mnt/Raid/Services/Immich/model-cache   (modelli ML)
  #
  # NON usare --userns=keep-id: postgres gira come uid 999 e si romperebbe.
  # ---------------------------------------------------------------------------

  virtualisation.oci-containers.containers = {

    "immich-postgres" = {
      image = "ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0";
      environment = {
        POSTGRES_USER = "postgres";
        POSTGRES_DB = "immich";
        POSTGRES_INITDB_ARGS = "--data-checksums";
        TZ = "Europe/Rome";
      };
      environmentFiles = [ config.sops.templates."immich.env".path ];
      volumes = [
        "/mnt/Raid/Services/Immich/postgres:/var/lib/postgresql/data:rw"
      ];
      log-driver = "journald";
      extraOptions = [
        "--network=immich_default"
        "--network-alias=immich-postgres"
        "--shm-size=128m"
      ];
    };

    "immich-redis" = {
      image = "docker.io/valkey/valkey:9";
      log-driver = "journald";
      extraOptions = [
        "--network=immich_default"
        "--network-alias=immich-redis"
      ];
    };

    "immich-machine-learning" = {
      image = "ghcr.io/immich-app/immich-machine-learning:v3.4.2";
      environment = {
        MACHINE_LEARNING_MODEL_REVISION = "v2";
        TZ = "Europe/Rome";
      };
      volumes = [
        "/mnt/Raid/Services/Immich/model-cache:/cache:rw"
      ];
      log-driver = "journald";
      extraOptions = [
        "--network=immich_default"
        "--network-alias=immich-machine-learning"
      ];
    };

    "immich-server" = {
      image = "ghcr.io/immich-app/immich-server:v3.4.2";
      environment = {
        TZ = "Europe/Rome";
        DB_HOSTNAME = "immich-postgres";
        DB_USERNAME = "postgres";
        DB_DATABASE_NAME = "immich";
        REDIS_HOSTNAME = "immich-redis";
        IMMICH_MACHINE_LEARNING_URL = "http://immich-machine-learning:3003";
      };
      environmentFiles = [ config.sops.templates."immich.env".path ];
      volumes = [
        "/mnt/Raid/Gallery/Immich:/data:rw"
        "/etc/localtime:/etc/localtime:ro"
      ];
      ports = [
        "9994:2283/tcp"
      ];
      log-driver = "journald";
      extraOptions = [
        "--network=immich_default"
        "--network-alias=immich-server"
      ];
    };
  };

  systemd.services."podman-network-immich_default" = {
    path = [ pkgs.podman ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "podman network rm -f immich_default";
    };
    script = ''
      podman network inspect immich_default || podman network create immich_default
    '';
    wantedBy = [ "multi-user.target" ];
  };

  systemd.services."podman-immich-postgres" = {
    after = [ "podman-network-immich_default.service" "sops-install-secrets.service" ];
    requires = [ "podman-network-immich_default.service" "sops-install-secrets.service" ];
    unitConfig.RequiresMountsFor = [ "/mnt/Raid/Services/Immich" ];
    serviceConfig.ExecStartPre = [
      (toString (pkgs.writeShellScript "immich-prep-postgres" ''
        mkdir -p /mnt/Raid/Services/Immich/postgres
        chown 999:999 /mnt/Raid/Services/Immich/postgres
        chmod 700 /mnt/Raid/Services/Immich/postgres
        ${pkgs.podman}/bin/podman rm -f immich-postgres 2>/dev/null || true
      ''))
    ];
    serviceConfig.Restart = lib.mkOverride 90 "always";
  };

  systemd.services."podman-immich-redis" = {
    after = [ "podman-network-immich_default.service" ];
    requires = [ "podman-network-immich_default.service" ];
    serviceConfig.Restart = lib.mkOverride 90 "always";
  };

  systemd.services."podman-immich-machine-learning" = {
    after = [ "podman-network-immich_default.service" ];
    requires = [ "podman-network-immich_default.service" ];
    unitConfig.RequiresMountsFor = [ "/mnt/Raid/Services/Immich/model-cache" ];
    serviceConfig.ExecStartPre = [
      (toString (pkgs.writeShellScript "immich-prep-ml" ''
        mkdir -p /mnt/Raid/Services/Immich/model-cache
        chmod 0775 /mnt/Raid/Services/Immich/model-cache
        ${pkgs.podman}/bin/podman rm -f immich-machine-learning 2>/dev/null || true
      ''))
    ];
    serviceConfig.Restart = lib.mkOverride 90 "always";
  };

  # il server parte solo quando db, redis e ml sono su
  systemd.services."podman-immich-server" = {
    after = [
      "podman-network-immich_default.service"
      "podman-immich-postgres.service"
      "podman-immich-redis.service"
      "podman-immich-machine-learning.service"
      "sops-install-secrets.service"
    ];
    requires = [
      "podman-network-immich_default.service"
      "podman-immich-postgres.service"
      "podman-immich-redis.service"
      "sops-install-secrets.service"
    ];
    unitConfig.RequiresMountsFor = [ "/mnt/Raid/Gallery/Immich" ];
    serviceConfig.ExecStartPre = [
      (toString (pkgs.writeShellScript "immich-prep-server" ''
        mkdir -p /mnt/Raid/Gallery/Immich
        chmod 0775 /mnt/Raid/Gallery/Immich
        # Immich controls a hidden .immich file in every folder at startup.
        # Without it the server stops with "Failed to read .../.immich".
        for folder in upload library thumbs encoded-video profile backups; do
          mkdir -p "/mnt/Raid/Gallery/Immich/$folder"
          chmod 0775 "/mnt/Raid/Gallery/Immich/$folder"
          touch "/mnt/Raid/Gallery/Immich/$folder/.immich"
          chmod 0644 "/mnt/Raid/Gallery/Immich/$folder/.immich"
        done
        ${pkgs.podman}/bin/podman rm -f immich-server 2>/dev/null || true
      ''))
    ];
    serviceConfig.Restart = lib.mkOverride 90 "always";
  };

  # cartelle: i media li crea Immich sotto /data, qui solo le radici
  #
  # /mnt/Raid/Gallery appartiene a denis, quindi systemd-tmpfiles salta
  # queste regole ("unsafe path transition", exit 73). Le cartelle e i
  # marker .immich li crea l'ExecStartPre del servizio, che gira da root.
  systemd.tmpfiles.rules = [
    "d /mnt/Raid/Gallery/Immich 0775 root root -"
    "d /mnt/Raid/Services/Immich 0755 root root -"
    "d /mnt/Raid/Services/Immich/postgres 0700 999 999 -"
    "d /mnt/Raid/Services/Immich/model-cache 0775 root root -"
  ];

  # porta pubblicata dal container (9994:2283), non quella interna
  networking.firewall.allowedTCPPorts = [ 9994 ];

  # CLI ufficiale: comando `immich` (upload, version check)
  environment.systemPackages = [ pkgs.immich-cli ];
}
