{
  networking.firewall = {
    enable = true;
    allowPing = true;
    # 22 ssh | 53 DNS tcp (AdGuard) | 80/443 nginx-proxy-manager
    # 9990 AdGuard UI | 9991 NPM UI | 9992 Navidrome | 9993 Vaultwarden
    # 9994 Immich  | 9995 Deemix (also declared in Services/Deemix.nix)
    allowedTCPPorts = [ 22 53 80 443 9990 9991 9992 9993 9994 9995 ];
    allowedUDPPorts = [ 53 ];
  };
}
