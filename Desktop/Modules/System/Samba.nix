# Samba file sharing for Windows and macOS clients.
{ pkgs, ... }:

{
  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "desktop";
        "netbios name" = "desktop";
        "server role" = "standalone server";
        "security" = "user";
        "map to guest" = "bad user";
        "guest account" = "nobody";
        "usershare allow guests" = "yes";
        "hosts allow" = "192.168.1. 10.0.0. 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
        "log level" = "1";
      };

      homes = {
        comment = "Home Directories";
        browseable = "no";
        "read only" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
        "valid users" = "denis";
      };

      public = {
        comment = "Public share";
        path = "/srv/public";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "yes";
        "force user" = "denis";
        "create mask" = "0664";
        "directory mask" = "0775";
      };
    };
  };

  # Windows name resolution and WS-Discovery.
  services.samba.nsswins = true;

  systemd.tmpfiles.rules = [
    "d /srv/public 0775 denis users -"
  ];

  # Run `sudo smbpasswd -a denis` once to add the Samba password.
  environment.systemPackages = [ pkgs.samba ];
}
