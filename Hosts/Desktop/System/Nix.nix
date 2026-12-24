# Nix daemon, binary caches, garbage collection and unfree packages.
{ ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@wheel" ];
    auto-optimise-store = true;
    keep-outputs = true;
    keep-derivations = true;
    connect-timeout = 5;
    download-attempts = 3;
    warn-dirty = false;

    # Extra binary caches, so rebuilds download instead of compile.
    extra-substituters = [
      "https://cache.lantian.pub/lantian"
      "https://sonora.cachix.org"
    ];
    extra-trusted-public-keys = [
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
    ];
  };

  # Automatic store optimisation and garbage collection.
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Steam, Discord and other unfree packages.
  nixpkgs.config.allowUnfree = true;
}
