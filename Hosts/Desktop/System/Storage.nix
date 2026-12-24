# Filesystems and mounts: local NTFS storage and CIFS shares on the server.
{ pkgs, ... }:

{
  boot.kernelModules = [ "cifs" ];

  environment.systemPackages = with pkgs; [ cifs-utils ];

  # StorageSSD (ext4): fai in modo che denis abbia tutti i permessi.
  systemd.services.storage-ssd-perms = {
    description = "Set ownership and permissions on /mnt/StorageSSD";
    after = [ "mnt-StorageSSD.mount" ];
    requires = [ "mnt-StorageSSD.mount" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      chown -R 1000:100 /mnt/StorageSSD
      chmod -R u+rwX /mnt/StorageSSD
    '';
  };

  systemd.services.storage-perms = {
    description = "Set ownership and permissions on /mnt/Storage";
    after = [ "mnt-Storage.mount" ];
    requires = [ "mnt-Storage.mount" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      chown -R 1000:100 /mnt/Storage
      chmod -R u+rwX /mnt/Storage
    '';
  };

  environment.etc."smb-credentials".text = ''
    username=Denis
    password=4
    domain=Server
  '';

  fileSystems = {
    "/mnt/Storage" = {
      device = "/dev/disk/by-label/Storage";
      fsType = "ext4";
      options = [
        "x-systemd.automount"
        "noauto"
        "nofail"
        "rw"
      ];
    };

    "/mnt/StorageSSD" = {
      device = "/dev/disk/by-label/StorageSSD";
      fsType = "ext4";
      options = [
        "x-systemd.automount"
        "noauto"
        "nofail"
        "rw"
      ];
    };

    "/mnt/Root" = {
      device = "//192.168.0.5/Root";
      fsType = "cifs";
      options = [
        "x-systemd.automount"
        "x-systemd.idle-timeout=60"
        "x-systemd.mount-timeout=10"
        "noauto"
        "nofail"
        "_netdev"
        "rw"
        "credentials=/etc/smb-credentials"
        "uid=1000"
        "gid=100"
        "forceuid"
        "forcegid"
        "file_mode=0777"
        "dir_mode=0777"
        "noperm"
        "iocharset=utf8"
      ];
    };

    "/mnt/Raid" = {
      device = "//192.168.0.5/Server";
      fsType = "cifs";
      options = [
        "x-systemd.automount"
        "x-systemd.idle-timeout=60"
        "x-systemd.mount-timeout=10"
        "noauto"
        "nofail"
        "_netdev"
        "rw"
        "credentials=/etc/smb-credentials"
        "uid=1000"
        "gid=100"
        "forceuid"
        "forcegid"
        "file_mode=0777"
        "dir_mode=0777"
        "noperm"
        "iocharset=utf8"
      ];
    };
  };
}
