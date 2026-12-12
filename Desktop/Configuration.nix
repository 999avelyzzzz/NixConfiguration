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
    ./Drives.nix
    ./Modules/System/Amd.nix
    ./Modules/System/Audio.nix
    ./Modules/System/Boot.nix
    ./Modules/System/Browser.nix
    ./Modules/System/Caches.nix
    ./Modules/System/Discovery.nix
    ./Modules/System/Display.nix
    ./Modules/System/EpicGames.nix
    ./Modules/System/Flatpak.nix
    ./Modules/System/Fonts.nix
    ./Modules/System/Gaming.nix
    ./Modules/System/Handbrake.nix
    ./Modules/System/HomeManager.nix
    ./Modules/System/Kernel.nix
    ./Modules/System/Portal.nix
    ./Modules/System/Locale.nix
    ./Modules/System/Network.nix
    ./Modules/System/Nix.nix
    ./Modules/System/Optimization.nix
    ./Modules/System/Packages.nix
    ./Modules/System/Printing.nix
    ./Modules/System/Samba.nix
    ./Modules/System/Services.nix
    ./Modules/System/Session.nix
    ./Modules/System/Users.nix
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
