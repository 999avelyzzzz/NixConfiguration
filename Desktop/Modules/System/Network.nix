# Wired, wireless, DNS, firewall, Bluetooth and the SSH server.
{ pkgs, ... }:

{
  networking = {
    hostName = "desktop";
    domain = "lan";

    networkmanager = {
      enable = true;
      # Let NetworkManager talk to systemd-resolved.
      dns = "systemd-resolved";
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
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "192.168.1.200" ];
      FallbackDNS = [ "1.1.1.1" "9.9.9.9" ];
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
}
