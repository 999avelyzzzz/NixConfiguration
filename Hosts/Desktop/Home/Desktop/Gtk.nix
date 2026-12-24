# GTK, icon and cursor assets.
# Home Manager installs the themes, but does not write settings.ini, cursor
# defaults or Qt configs: Mandara Studio owns those files, so its changes
# stay writable. Missing files get a writable baseline once; Nix never
# replaces them on later switches.
{ config, lib, pkgs, ... }:

let
  home = config.home.homeDirectory;
  configHome = "${home}/.config";

  gtk3Ini = ''
    [Settings]
    gtk-theme-name=adw-gtk3-dark
    gtk-icon-theme-name=Papirus-Dark
    gtk-font-name=Iosevka Nerd Font 11
    gtk-cursor-theme-name=TheDot-Dark
    gtk-cursor-theme-size=24
    gtk-application-prefer-dark-theme=true
  '';

  gtk4Ini = ''
    [Settings]
    gtk-icon-theme-name=Papirus-Dark
    gtk-font-name=Iosevka Nerd Font 11
    gtk-cursor-theme-name=TheDot-Dark
    gtk-cursor-theme-size=24
  '';

  qtctConf = toolkit: ''
    [Appearance]
    color_scheme_path=${configHome}/${toolkit}/colors/noctalia.conf
    custom_palette=true
    icon_theme=Papirus-Dark
    style=Fusion

    [Fonts]
    general="Iosevka Nerd Font,11,-1,5,50,0,0,0,0,0"
    fixed="Iosevka Nerd Font Mono,11,-1,5,50,0,0,0,0,0"
  '';

  # Mandara's own fontconfig drop-in lists 1186 <contains> rules under one
  # <or>; Firefox evaluates it on a small compositor stack and crashes.
  # Keep Mandara's families here and leave its fontconfig/browsers sync off.
  mandaraFontconfig = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <!-- Mandara typography aliases, lightweight version for browsers. -->
    <fontconfig>
      <alias binding="strong">
        <family>sans-serif</family>
        <prefer><family>Inter</family><family>Alexandria</family></prefer>
      </alias>
      <alias binding="strong">
        <family>serif</family>
        <prefer><family>Inter</family><family>Alexandria</family></prefer>
      </alias>
      <alias binding="strong">
        <family>monospace</family>
        <prefer><family>Iosevka Nerd Font Mono</family><family>Alexandria</family></prefer>
      </alias>
      <alias binding="strong">
        <family>system-ui</family>
        <prefer><family>Inter</family><family>Alexandria</family></prefer>
      </alias>
      <match target="pattern">
        <test name="family" compare="eq"><string>Inter</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
      <match target="pattern">
        <test name="family" compare="eq"><string>Iosevka Nerd Font Mono</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
      <match target="pattern">
        <test name="family" compare="eq"><string>Adwaita Sans</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
      <match target="pattern">
        <test name="family" compare="eq"><string>Cantarell</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
      <match target="pattern">
        <test name="family" compare="eq"><string>DejaVu Sans</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
      <match target="pattern">
        <test name="family" compare="eq"><string>Noto Sans</string></test>
        <edit name="family" mode="append" binding="strong"><string>Alexandria</string></edit>
      </match>
    </fontconfig>
  '';
in
{
  home.packages = with pkgs; [
    adw-gtk3
    papirus-icon-theme
    thedot-cursors
  ];

  xdg.configFile."fontconfig/conf.d/51-mandara-lite.conf".text = mandaraFontconfig;

  home.activation.mandaraDesktopDefaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    write_if_missing() {
      file="$1"
      if [ -L "$file" ] || [ ! -e "$file" ]; then
        run rm -f "$file"
        printf '%s' "$2" | run install -Dm644 /dev/stdin "$file"
      fi
    }

    write_if_missing "${configHome}/gtk-3.0/settings.ini" '${gtk3Ini}'
    write_if_missing "${configHome}/gtk-4.0/settings.ini" '${gtk4Ini}'
    write_if_missing "${configHome}/qt5ct/qt5ct.conf" '${qtctConf "qt5ct"}'
    write_if_missing "${configHome}/qt6ct/qt6ct.conf" '${qtctConf "qt6ct"}'
  '';
}
