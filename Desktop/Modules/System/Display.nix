# Display and keyboard settings. There is no X server: Hyprland runs Wayland.
{ ... }:

{
  services.xserver.enable = false;
  services.xserver.xkb = {
    layout = "it";
    variant = "";
  };

  console.keyMap = "it2";

  # DDC/CI for ddcutil and the brightness slider of noctalia.
  hardware.i2c.enable = true;
  services.udev.extraRules = ''
    KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
  '';
}
