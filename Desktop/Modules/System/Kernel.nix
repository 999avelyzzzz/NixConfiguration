# Kernel choice, modules and modprobe options.
#
# Secure Boot is done by the CachyOS EAC kernel, not by lanzaboote.
# The cachyos-eac module brings the signed kernel and, with enableBootloader,
# it writes the boot entries itself.
#
# That module rejects boot.extraModulePackages, so out-of-tree modules such as
# v4l2loopback cannot be added on this kernel.
{ ... }:

{
  cachyos-eac = {
    enable = true;
    enableBootloader = true;
  };
  services.epic-eac.enable = true;

  boot.kernelModules = [
    "i2c-dev"
    "hid_apple"
    "hid-playstation"
    "uinput"
    "wireguard"
    "ntfs3"
    "tcp_bbr"
    "sch_cake"
  ];

  boot.kernelParams = [
    # Poll the mouse faster.
    "usbhid.mousepoll=1"
  ];

  boot.extraModprobeConfig = ''
    options hid_apple fnmode=2
  '';
}
