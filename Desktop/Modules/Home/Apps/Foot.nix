# Foot terminal. Uses the noctalia colour theme and Iosevka Nerd Font.
{ ... }:

{
  programs.foot = {
    enable = true;

    settings = {
      main = {
        include = "~/.config/foot/themes/noctalia";
        font = "Iosevka Nerd Font:size=12";
        pad = "10x10";
      };

      key-bindings = {
        font-increase = "Control+plus Control+equal Control+KP_Add";
        font-decrease = "Control+minus Control+KP_Subtract";
      };
    };
  };
}
