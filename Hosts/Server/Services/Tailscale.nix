{ config, pkgs, lib, ... }:
# Tailscale: token in sops secrets + nodo di uscita (exit node)
# + subnet router per la LAN 192.168.0.0/24.
# Dopo il rebuild: console Tailscale -> Machines -> server -> "..." ->
# Edit route settings -> spunta "Use as exit node" e la route 192.168.0.0/24.
{
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "server";   # exit node: abilita l'IP forwarding
    openFirewall = true;             # UDP 41641
    authKeyFile = config.sops.secrets.tailscale_authkey.path;

    # authKeyParameters = {
    #   preauthorized = true;
    #   tags = [ "tag:server" ];
    # };

    # --advertise-exit-node e --advertise-routes servono al primo login (tailscale up)
    extraUpFlags = [
      "--advertise-exit-node"
      "--advertise-routes=192.168.0.0/24"
    ];

    # ...e qui ad ogni boot (tailscaled-set), così le route 0.0.0.0/0 e
    # 192.168.0.0/24 restano annunciate anche se la auth key è scaduta
    # o il nodo è già loggato.
    extraSetFlags = [
      "--advertise-exit-node"
      "--advertise-routes=192.168.0.0/24"
      # Tailscale NON tocca il DNS di questa macchina: il DNS resta
      # separato (AdGuard in LAN, risoluzione locale del server).
      "--accept-dns=false"
    ];

    permitCertUid = "root";
  };

  # necessario per accettare il traffico in uscita quando fa da exit node
  networking.firewall.checkReversePath = "loose";

}
