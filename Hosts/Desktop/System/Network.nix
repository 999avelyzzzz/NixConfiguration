# Wired, wireless, DNS, firewall, Bluetooth and the SSH server.
{ pkgs, lib, ... }:

{
  networking = {
    hostName = "Desktop";
    domain = "lan";

    networkmanager = {
      enable = true;
      # NetworkManager does not touch DNS. resolved is the only resolver.
      # The resolved module sets this to "systemd-resolved", so force it.
      dns = lib.mkForce "none";
      plugins = [ pkgs.networkmanager-openvpn ];

      # Static address on the wired port. Declared here, not in the GUI.
      # DNS is not set here: with dns = "none", resolved does all the DNS work.
      ensureProfiles.profiles."Wired connection 1" = {
        connection = {
          id = "Wired connection 1";
          type = "ethernet";
          interface-name = "enp7s0";
          autoconnect = "true";
          permissions = ""; # Available to all users.
        };
        ipv4 = {
          method = "manual";
          addresses = "192.168.0.2/24";
          gateway = "192.168.0.1";
          dns-search = "";
          # The GUI checkbox. With method = "manual" it has no effect.
          ignore-auto-dns = "true";
        };
        ipv6.addr-gen-mode = "default";
        ipv6.method = "auto";
      };
    };

    firewall = {
      enable = true;
      # Tailscale routes traffic back in through its own interface.
      checkReversePath = "loose";
      allowedTCPPorts = [ 22 ];
    };
  };

  # NetworkManager handles Wi-Fi. Do not enable networking.wireless too.
  # One DNS server for the whole machine, and no fallback server.
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "192.168.0.5" ];
      FallbackDNS = "";
      DNSSEC = "allow-downgrade";
      DNSOverTLS = "opportunistic";
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Experimental = true;
      FastConnectable = true;
    };
  };

  services.blueman.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  boot.kernelModules = [ "cifs" ];

  environment.systemPackages = with pkgs; [ cifs-utils ];

  environment.etc."smb-credentials".text = ''
    username=Denis
    password=4
    domain=Server
  '';

  fileSystems = {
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
