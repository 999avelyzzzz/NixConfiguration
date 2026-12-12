# Wired, wireless, DNS, firewall, Bluetooth and the SSH server.
{ pkgs, lib, ... }:

{
  networking = {
    hostName = "desktop";
    domain = "lan";

    networkmanager = {
      enable = true;
      # NetworkManager does not touch DNS. resolved is the only resolver.
      # The resolved module sets this to "systemd-resolved", so force it.
      dns = lib.mkForce "none";
      plugins = [ pkgs.networkmanager-openvpn ];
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

  # SMB shares of 192.168.0.5. They mount on first access under /mnt.
  # The login lives in /etc/smb-credentials, not in the mount options.
  # Note: the password is readable in the Nix store.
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
