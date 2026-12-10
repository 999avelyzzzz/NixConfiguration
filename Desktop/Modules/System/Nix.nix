# Nix daemon settings and unfree packages.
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
  };

  # Steam, Discord and other unfree packages.
  nixpkgs.config.allowUnfree = true;
}
