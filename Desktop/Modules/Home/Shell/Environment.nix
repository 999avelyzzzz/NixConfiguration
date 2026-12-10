# Session variables: editor, terminal, Wayland, GPU and app defaults.
{ ... }:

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

    # Wayland
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    CLUTTER_BACKEND = "wayland";

    # Desktop name
    XDG_CURRENT_DESKTOP = "Umbriel";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "umbriel";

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
