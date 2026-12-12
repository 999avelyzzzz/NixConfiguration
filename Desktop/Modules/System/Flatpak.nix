# Flatpak. The desktop portal lives in Portal.nix.
{ ... }:

{
  services.flatpak = {
    enable = true;
    packages = [
      "org.vinegarhq.Sober"
    ];
  };
}
