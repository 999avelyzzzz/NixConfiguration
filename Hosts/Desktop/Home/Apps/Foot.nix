# Foot terminal. Uses the noctalia colour theme and Iosevka Nerd Font.
{ pkgs, ... }:

{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        include = "~/.config/foot/themes/noctalia";
        # Iosevka for every style: normal, bold, italic and bold italic.
        font = "Iosevka Nerd Font:size=12";
        pad = "18x18";
        dpi-aware = "no";
        shell = "${pkgs.zsh}/bin/zsh";
      };

      # Below 1.0, so the Hyprland blur shows behind the window.
      # foot names the section after the colour scheme.
      "colors-dark".alpha = 0.85;

      key-bindings = {
        font-increase = "Control+plus Control+equal Control+KP_Add";
        font-decrease = "Control+minus Control+KP_Subtract";
      };
    };
  };
}
