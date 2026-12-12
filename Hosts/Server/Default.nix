{ inputs, ... }:

{
  imports = [
    inputs.home-manager-stable.nixosModules.default
    inputs.sops-nix.nixosModules.sops

    ./Hardware.nix

    ./System/Boot.nix
    ./System/Firewall.nix
    ./System/HomeManager.nix
    ./System/Locale.nix
    ./System/Networking.nix
    ./System/Packages.nix
    ./System/Podman.nix
    ./System/Storage.nix
    ./System/Users.nix
    ./System/XServer.nix

    ./Sops.nix

    ./Services/AdGuardHome.nix
    ./Services/Cloudflared.nix
    ./Services/Deemix.nix
    ./Services/Immich.nix
    ./Services/Navidrome.nix
    ./Services/NginxProxyManager.nix
    ./Services/Samba.nix
    ./Services/Tailscale.nix
    ./Services/Vaultwarden.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
  services.openssh.enable = true;
  system.stateVersion = "26.11";
}
