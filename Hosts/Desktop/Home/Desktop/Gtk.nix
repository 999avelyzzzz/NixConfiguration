# GTK theme, icons and cursor.
{ pkgs, ... }:

{

  programs.theDotCursor = {
    enable = true;
    size = 24;
  };

  gtk = {
    enable = true;

    font = {
      name = "Iosevka Nerd Font";
      package = pkgs.nerd-fonts.iosevka;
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

  };
}
