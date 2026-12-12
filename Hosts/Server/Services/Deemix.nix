{ config, pkgs, lib, ... }:

# ---------------------------------------------------------------------------
# Deemix — binario headless (Node 16 / pkg) che espone la web UI su una porta.
#
# Prima qui c'era l'AppImage (Electron) estratta e patchata per il single user.
# Ora il file nel repo è `Assets/Deemix`: è lo stesso `deemix-gui 2022.12.14`,
# ma già impacchettato come eseguibile senza Electron. Il server legge tutto
# dalle sue option, quindi non serve più patchare app.asar:
#
#   --port / --host / --locationbase
#   --singleuser            (oppure DEEMIX_SINGLE_USER=true)
#   DEEMIX_DATA_DIR         -> config (login.json, config.json, queue, logs)
#   DEEMIX_MUSIC_DIR        -> musica
#
# Con isSingleUser=true il server legge login.json ad ogni /api/connect e lo
# manda al browser (autologin), quindi l'ARL è salvato lato server.
#
# IMPORTANTE: il binario è pkg, cioè ha il payload JS appeso in fondo al file e
# l'offset scritto dentro. NON usare patchelf/autoPatchelfHook: spostando il
# file il payload non si trova più e all'avvio esce
# "SyntaxError: Invalid or unexpected token" da pkg/prelude. Per questo il
# binario va copiato così com'è e le librerie si danno con LD_LIBRARY_PATH:
# l'interprete /lib64/ld-linux-x86-64.so.2 lo mette nix-ld (programs.nix-ld,
# già attivo in Modules/Packages.nix), libstdc++/libgcc_s li mettiamo noi.
#
# DATI (path fisso e deterministico)
#   config  -> /var/lib/deemix/config
#   cache   -> /var/lib/deemix/.cache
#   musica  -> /mnt/Raid/Music             (downloadLocation in config.json)
#
# login.json viene scritto ad ogni avvio a partire dal segreto sops: se cambi
# ARL, aggiorni secrets.yaml (sops) e riavvii il servizio.
#
# ATTENZIONE: deemix non ha login suo, chi raggiunge la porta scarica col tuo
# ARL. Tienila sulla LAN o passaci da Tailscale, non su internet.
# ---------------------------------------------------------------------------

let
  # binario dentro il repo, committato con git add -f
  deemixSrc = ../Assets/Deemix;

  # copia nel store senza toccarla (vedi commento sul payload pkg)
  deemix = pkgs.runCommand "deemix-2022.12.14" {
    meta.mainProgram = "deemix";
  } ''
    install -Dm755 ${deemixSrc} $out/bin/deemix
  '';

  # login.json è generato da sops (Hosts/Server/Sops.nix) con l'ARL.

  port = 9995;
  stateDir = "/var/lib/deemix";
  dataDir = "${stateDir}/config";
  musicDir = "/mnt/Raid/Music";
in
{
  users.groups.deemix = { };

  users.users.deemix = {
    isSystemUser = true;
    group = "deemix";
    home = stateDir; # la crea StateDirectory, non serve createHome
    # shared group with Samba so denis and deemix can both read/write music
    extraGroups = [ "smb-shared" ];
  };

  systemd.services.deemix = {
    description = "Deemix web UI (bin)";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "sops-install-secrets.service" ];
    requires = [ "sops-install-secrets.service" ];
    # parte solo se il disco della musica è montato
    unitConfig.RequiresMountsFor = [ musicDir ];

    # Gira come root (prefisso "+"): crea le cartelle e installa login.json
    # dal segreto sops. Prima era un preStart come utente deemix, ma il file
    # reso da sops e' di root: solo root puo' leggerlo e copiarlo.
    # Una riga per comando: systemd non accetta testi su piu' righe qui.
    serviceConfig.ExecStartPre = [
      "+${pkgs.coreutils}/bin/install -d -o deemix -g deemix -m 0700 ${dataDir} ${dataDir}/queue ${dataDir}/logs ${dataDir}/spotify"
      "+${pkgs.coreutils}/bin/install -o deemix -g deemix -m 0600 ${config.sops.templates."deemix-login.json".path} ${dataDir}/login.json"
    ];

    environment = {
      HOME = stateDir;
      # libstdc++ / libgcc_s per il binario pkg (glibc la porta nix-ld)
      LD_LIBRARY_PATH = "${pkgs.stdenv.cc.cc.lib}/lib";
      # path fisso del config: senza questo deemix sceglie la cartella da solo.
      # La barra finale è OBBLIGATORIA: deemix concatena "login.json" senza
      # separatore, quindi senza "/" cercherebbe ".../configlogin.json".
      DEEMIX_DATA_DIR = "${dataDir}/";
      DEEMIX_MUSIC_DIR = musicDir;
      XDG_CONFIG_HOME = "${stateDir}/.config";
      XDG_CACHE_HOME = "${stateDir}/.cache";
      XDG_DATA_HOME = "${stateDir}/.local/share";
      XDG_MUSIC_DIR = musicDir;
      XDG_RUNTIME_DIR = "/run/deemix";
      TZ = "Europe/Rome";
      # login unico: il server passa l'ARL a ogni browser
      DEEMIX_SINGLE_USER = "true";
    };

    serviceConfig = {
      User = "deemix";
      Group = "deemix";
      WorkingDirectory = stateDir;
      StateDirectory = "deemix";
      RuntimeDirectory = "deemix";
      RuntimeDirectoryMode = "0700";

      # non è più Electron: è solo server, quindi niente X e niente xvfb-run
      ExecStart = ''
        ${lib.getExe deemix} --port ${toString port} --host 0.0.0.0 --singleuser
      '';

      Restart = "always";
      RestartSec = 10;
      UMask = "0002";
      TimeoutStopSec = 20;
    };
  };

  # la cartella musica deve essere scrivibile dall'utente del servizio
  systemd.tmpfiles.rules = [
    "d ${musicDir} 2775 deemix smb-shared -"
    "d /var/lib/deemix 0755 deemix deemix -"
  ];

  # fix existing tree ownership/modes so deemix and denis share read/write access
  system.activationScripts.deemix-music-permissions = {
    text = ''
      if [ -d "${musicDir}" ]; then
        chgrp smb-shared "${musicDir}" || true
        chmod 2775 "${musicDir}" || true
        find "${musicDir}" -type d -exec chgrp smb-shared {} + || true
        find "${musicDir}" -type d -exec chmod 2775 {} + || true
        find "${musicDir}" -type f -exec chgrp smb-shared {} + || true
        find "${musicDir}" -type f -exec chmod 0664 {} + || true
      fi
    '';
  };

  networking.firewall.allowedTCPPorts = [ port ];
}
