# Bootloader and boot behaviour.
#
# Secure Boot is handled by the CachyOS EAC kernel module in Kernel.nix.
# There is no lanzaboote here.
{ pkgs, ... }:

{
  boot.loader = {
    systemd-boot = {
      enable = true;
      consoleMode = "auto";
      # Keep the last 10 generations in the menu.
      configurationLimit = 10;
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    timeout = 5;
  };

  boot.tmp.cleanOnBoot = true;
  boot.supportedFilesystems = [ "ntfs" "ntfs3" "exfat" "vfat" "ext4" ];

  # AppImage support.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # sbctl and mokutil manage the Secure Boot keys of the CachyOS EAC kernel.
  environment.systemPackages = with pkgs; [ sbctl mokutil ];
}
