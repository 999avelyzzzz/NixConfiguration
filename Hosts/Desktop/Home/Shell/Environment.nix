# Session variables: editor, terminal, Wayland, GPU and app defaults.
{ pkgs, ... }:

{
  home.sessionVariables = {
    # Editor and pager
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "less -R";
    MANPAGER = "nvim +Man!";
    LESS = "-R -i -M";

    # Terminal
    TERMINAL = "foot";
    SHELL = "${pkgs.zsh}/bin/zsh";

    # Wayland
    # Electron apps (Discord, Freebuff, VS Code) run on XWayland.
    # Native Wayland Electron has slow typing and stutter here.
    ELECTRON_OZONE_PLATFORM_HINT = "x11";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    CLUTTER_BACKEND = "wayland";

    # Desktop name
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "hyprland";

    # AMD GPU
    LIBVA_DRIVER_NAME = "radeonsi";
    VDPAU_DRIVER = "radeonsi";

    # Steam: extra Proton builds from the user folder
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "$HOME/.steam/root/compatibilitytools.d";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/share/flatpak/exports/bin"
  ];
}
