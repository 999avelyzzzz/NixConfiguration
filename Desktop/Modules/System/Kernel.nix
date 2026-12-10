# Kernel choice, modules and modprobe options.
#
# Secure Boot is done by the CachyOS EAC kernel, not by lanzaboote.
# The cachyos-eac module below brings the signed kernel and, with
# enableBootloader, it writes the boot entries itself.
{ config, pkgs, ... }:

{
  cachyos-eac = {
    enable = true;
    enableBootloader = true;
  };
  services.epic-eac.enable = true;

  boot.kernelModules = [
    "v4l2loopback"
    "i2c-dev"
    "hid_apple"
    "hid-playstation"
    "uinput"
    "wireguard"
    "ntfs3"
    "tcp_bbr"
    "sch_cake"
  ];

  # OBS Virtual Camera.
  boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];

  boot.kernelParams = [
    # Poll the mouse faster.
    "usbhid.mousepoll=1"
  ];

  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=1 close_delay=0 card_label="OBS Virtual Camera" exclusive_caps=1
    options hid_apple fnmode=2
  '';
}
