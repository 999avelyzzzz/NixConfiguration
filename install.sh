sudo nixos-rebuild switch --flake ~/NixConfiguration#Desktop \
  --option extra-experimental-features "nix-command flakes"
