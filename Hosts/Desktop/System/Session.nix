# Login screen, compositor, keyring and policy kit.
{ pkgs, ... }:

{
  # Noctalia greeter.
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor.size = 24;
      keyboard.layout = "it";
    };
    # Same cursor as the desktop. Comes from the thedot-flake overlay.
    cursorTheme = {
      package = pkgs.thedot-cursors;
      name = "TheDot-Dark";
    };
  };

  # Wayland compositor and file manager.
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  programs.luciole.enable = true;

  services.dbus.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;
  security.rtkit.enable = true;
}
