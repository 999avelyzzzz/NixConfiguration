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
      DNSSEC = "no";
      DNSOverTLS = "no";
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
}
