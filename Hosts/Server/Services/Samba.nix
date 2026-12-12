{
  users.groups.smb-shared = {};

  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "server";
        "server string" = "smbnix";
        "netbios name" = "smbnix";
        "security" = "user";

        "use sendfile" = "yes";
        "socket options" = "TCP_NODELAY";

        "hosts allow" = "192.168.0. 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
        "guest account" = "nobody";
        "map to guest" = "bad user";
      };

      "Server" = {
        "path" = "/mnt/Raid/";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "denis";
        "force user" = "denis";
        "force group" = "smb-shared";
        "create mask" = "0664";
        "directory mask" = "0775";
        "force create mode" = "0664";
        "force directory mode" = "0775";
      };

        "Root" = {
        "path" = "/";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "denis";
        "force user" = "denis";
        "force group" = "smb-shared";
        "create mask" = "0664";
        "directory mask" = "0775";
        "force create mode" = "0664";
        "force directory mode" = "0775";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
