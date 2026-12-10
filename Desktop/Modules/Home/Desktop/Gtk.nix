# GTK theme, icons and cursor.
{ pkgs, ... }:

{
  gtk = {
    enable = true;

    font = {
      name = "Comfortaa";
      package = pkgs.comfortaa;
      size = 11;
    };

    theme = {
      name = "adw-gtk3";
      package = pkgs.adw-gtk3;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    # The cursor comes from Cursor.nix (home.pointerCursor).
  };
}
