# Fonts. Iosevka Nerd Font is the system monospace font.
{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    liberation_ttf
  ];

  fonts.fontconfig = {
    enable = true;
    antialias = true;
    hinting.enable = true;
    subpixel.rgba = "rgb";

    defaultFonts = {
      monospace = [ "Iosevka Nerd Font" "Iosevka NF" ];
      sansSerif = [ "Iosevka Nerd Font" "Iosevka NF" ];
      serif = [ "Iosevka Nerf Font" "Iosevka NF" ];
      emoji = [ "Noto Color Emoji" ];
    };

    # The noctalia config asks for "Iosevka NF". Nerd Fonts v3 names the family
    # "Iosevka Nerd Font", so add an alias for the old name.
    localConf = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
      <fontconfig>
        <alias binding="same">
          <family>Iosevka NF</family>
          <prefer><family>Iosevka Nerd Font</family></prefer>
        </alias>
        <alias binding="same">
          <family>Iosevka</family>
          <prefer><family>Iosevka Nerd Font</family></prefer>
        </alias>
      </fontconfig>
    '';
  };
}
