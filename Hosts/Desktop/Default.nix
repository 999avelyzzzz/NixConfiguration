# System entry point. Every module keeps one small job.
{ inputs, ... }:

{
  imports = [
    # Flake modules
    inputs.home-manager.nixosModules.default
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.mandara.nixosModules.default
    inputs.cachyos.nixosModules.cachyos-eac

    # Local modules
    ./Hardware.nix
    ./System/Amd.nix
    ./System/Audio.nix
    ./System/Boot.nix
    ./System/Discovery.nix
    ./System/Display.nix
    ./System/Flatpak.nix
    ./System/Fonts.nix
    ./System/Gaming.nix
    ./System/HomeManager.nix
    ./System/Kernel.nix
    ./System/Locale.nix
    ./System/Network.nix
    ./System/Nix.nix
    ./System/Optimization.nix
    ./System/Packages.nix
    ./System/Portal.nix
    ./System/Printing.nix
    ./System/Samba.nix
    ./System/Services.nix
    ./System/Session.nix
    ./System/Storage.nix
    ./System/Users.nix
  ];

  programs.dconf.enable = true;

  system.stateVersion = "26.11";
}
