# Gamepads: Xbox, PlayStation 4/5, Steam and Logitech wheels.
# Kernel modules are listed in Kernel.nix.
{ pkgs, ... }:

{
  hardware = {
    # /dev/uinput: needed by Wine, Steam Input and the Handbrake bridge.
    uinput.enable = true;

    # Steam Controller, Steam Deck and the udev rules of Steam.
    steam-hardware.enable = true;

    # Xbox pads over Bluetooth.
    xpadneo.enable = true;

    # Xbox One/Series pads over the wireless dongle, and Xbox 360 pads.
    xone.enable = true;

    # Logitech G25, G27, G29 and G920 wheels with force feedback.
    new-lg4ff.enable = true;
  };

  services.udev.extraRules = ''
    KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"
    KERNEL=="uinput", GROUP="input", MODE="0660"
    # Sony PlayStation controllers
    SUBSYSTEM=="usb", ATTR{idVendor}=="054c", TAG+="uaccess", MODE="0660"
    # Microsoft Xbox controllers
    SUBSYSTEM=="usb", ATTR{idVendor}=="045e", TAG+="uaccess", MODE="0660"
    # Logitech wheels
    SUBSYSTEM=="usb", ATTR{idVendor}=="046d", TAG+="uaccess", MODE="0660"
  '';

  # Tools to test pads and wheels.
  environment.systemPackages = with pkgs; [
    evtest
    jstest-gtk
    antimicrox
  ];
}
