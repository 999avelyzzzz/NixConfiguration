# Foot terminal. Colours are declared here; Iosevka Nerd Font everywhere.
{ pkgs, ... }:

{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        # Iosevka for every style: normal, bold, italic and bold italic.
        font = "Iosevka Nerd Font:size=12";
        pad = "18x18";
        dpi-aware = "no";
        shell = "${pkgs.zsh}/bin/zsh";
        # Theme written by Mandara's official Foot template.
        include = "~/.config/foot/themes/noctalia";
      };

      # Below 1.0, so semitransparent windows let the desktop show through.
      # foot names the section after the colour scheme.
      "colors-dark" = {
        alpha = 0.85;
        foreground = "f2f3f3";
        background = "000000";
        regular0 = "1b2b37";
        regular1 = "fd4663";
        regular2 = "7acbe7";
        regular3 = "8199e0";
        regular4 = "9d89d8";
        regular5 = "a2d0fa";
        regular6 = "b1a4e7";
        regular7 = "afb4b6";
        bright0 = "5f6b6f";
        bright1 = "ff6a7b";
        bright2 = "7adeff";
        bright3 = "8aa8ff";
        bright4 = "af94ff";
        bright5 = "bfe0ff";
        bright6 = "c2b3ff";
        bright7 = "f2f3f3";
        selection-foreground = "afb4b6";
        selection-background = "1b2b37";
        cursor = "000000 f2f3f3";
      };

      key-bindings = {
        font-increase = "Control+plus Control+equal Control+KP_Add";
        font-decrease = "Control+minus Control+KP_Subtract";
      };
    };
  };
}
