# System entry point. Every module keeps one small job.
{ inputs, ... }:

{
  imports = [
    # Flake modules
    inputs.home-manager.nixosModules.default
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.luciole.nixosModules.default
    inputs.waterfox.nixosModules.default
    inputs.cachyos.nixosModules.cachyos-eac
    inputs.cachyos.nixosModules.epic-eac

    # Local modules
    ./Hardware.nix
    ./System/Amd.nix
    ./System/Audio.nix
    ./System/Boot.nix
    ./System/Browser.nix
    ./System/Caches.nix
    ./System/Discovery.nix
    ./System/Display.nix
    ./System/EpicGames.nix
    ./System/Flatpak.nix
    ./System/Fonts.nix
    ./System/Gaming.nix
    ./System/Handbrake.nix
    ./System/HomeManager.nix
    ./System/Kernel.nix
    ./System/Portal.nix
    ./System/Locale.nix
    ./System/Network.nix
    ./System/Nix.nix
    ./System/Optimization.nix
    ./System/Packages.nix
    ./System/Printing.nix
    ./System/Samba.nix
    ./System/Services.nix
    ./System/Session.nix
    ./System/Users.nix
  ];

  fileSystems."/mnt/Storage" = {
    device = "/dev/disk/by-label/Storage";
    fsType = "ntfs3";
    options = [
      "x-systemd.automount"
      "noauto"
      "nofail"
      "rw"
      "uid=1000"
      "gid=100"
      "dmask=022"
      "fmask=133"
    ];
  };

  programs.dconf.enable = true;

  system.stateVersion = "26.11";
}
