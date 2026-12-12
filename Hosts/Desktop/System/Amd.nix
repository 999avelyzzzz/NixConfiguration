# AMD GPU stack: amdgpu kernel driver, Mesa, VA-API, Vulkan.
{ pkgs, ... }:

{
  boot.initrd.kernelModules = [ "amdgpu" ];

  boot.kernelParams = [
    # Unlock every power and clock feature of amdgpu.
    "amdgpu.ppfeaturemask=0xffffffff"
    # Recover the GPU instead of freezing on a ring timeout.
    "amdgpu.gpu_recovery=1"
  ];

  services.xserver.videoDrivers = [ "amdgpu" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      mesa
      libva
      libva-utils
      libva-vdpau-driver
      libvdpau-va-gl
      vulkan-loader
      vulkan-tools
      vulkan-validation-layers
    ];

    extraPackages32 = with pkgs.pkgsi686Linux; [
      mesa
      libva
      vulkan-loader
    ];
  };

  # Hardware video decode and old VDPAU apps.
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "radeonsi";
    VDPAU_DRIVER = "radeonsi";
  };

  environment.systemPackages = with pkgs; [
    radeontop
    mesa-demos
  ];
}
