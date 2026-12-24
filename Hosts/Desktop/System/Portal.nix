# XDG desktop portals.
# Niri's module configures the Niri portals (GNOME for screen capture, GTK as
# fallback); GTK is the common fallback everywhere else. Skwir registers itself
# as the Niri file chooser through Home Manager.
{ pkgs, ... }:

{
  xdg.portal = {
    enable = true;

    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];

    config.common = {
      default = [ "gtk" ];
    };
  };
}
