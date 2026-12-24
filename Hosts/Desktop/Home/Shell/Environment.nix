# Session variables: editor, terminal, Wayland and GPU defaults.
{ config, pkgs, ... }:

{
  home.sessionVariables = {
    # Explicit XDG path, used by tmux's generated theme include.
    XDG_CONFIG_HOME = "${config.home.homeDirectory}/.config";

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
    QT_QPA_PLATFORMTHEME = "qt5ct";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    CLUTTER_BACKEND = "wayland";

    # Desktop name
    XDG_CURRENT_DESKTOP = "niri";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "niri";

    # AMD GPU
    LIBVA_DRIVER_NAME = "radeonsi";
    VDPAU_DRIVER = "radeonsi";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/share/flatpak/exports/bin"
  ];
}
