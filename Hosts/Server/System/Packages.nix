{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    neovim
    git
    wget
    openssl
    curl
    tmux
    fastfetch
    compose2nix
    btrfs-progs
    sops
    age
    eza
    bat
  ];
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    openssl
    curl
    libuuid
  ];
}
