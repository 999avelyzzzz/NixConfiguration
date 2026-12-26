sudo nixos-rebuild switch --flake "$HOME/NixConfiguration#Desktop" \
  --option extra-experimental-features "nix-command flakes"
#
