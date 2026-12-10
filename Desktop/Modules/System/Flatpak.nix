# Flatpak and the XDG desktop portal.
{ ... }:

{
  xdg.portal = {
    enable = true;
    config.common.default = "*";
  };

  services.flatpak = {
    enable = true;
    packages = [
      "org.vinegarhq.Sober"
    ];
  };
}
