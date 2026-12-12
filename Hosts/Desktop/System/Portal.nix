# XDG desktop portal, for the whole system and for Flatpak apps.
# Hyprland handles screen capture and shortcuts, luciole is the file picker,
# GTK is the fallback for everything else.
{ config, pkgs, ... }:

{
  xdg.portal = {
    enable = true;

    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      config.programs.luciole.package
      pkgs.xdg-desktop-portal-gtk
    ];

    config.common = {
      default = [
        "hyprland"
        "luciole"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];
    };
  };
}
