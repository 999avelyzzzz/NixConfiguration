# Login screen (Mandara Login), Niri compositor and keyring.
{ ... }:

{
  # Mandara Shell system-wide: polkit agent, portals, fonts, desktop services
  # and its own greeter.
  programs.mandara = {
    enable = true;
    binaryCache.enable = true;
    monitorBrightness.enable = true;
    greeter = {
      enable = true;
      unlockKeyring = true;
    };
  };

  # Greeter settings: Italian keyboard layout and Niri as the default session.
  environment.etc."mandara/greeter.toml".text = ''
    [keyboard]
    layout = "us"

    [session]
    default = "niri"
  '';

  # Niri Wayland compositor. Skwir replaces Nautilus as file manager and
  # file chooser (see Home/Apps/Skwir.nix).
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  # Qt apps read their palette and icon theme from qt6ct/qt5ct, which Mandara
  # writes (Qt 5 and Qt 6 apps are both covered).
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  services.dbus.enable = true;
  services.gnome.gnome-keyring.enable = true;
}
