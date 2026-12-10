# Printing with CUPS.
{ pkgs, ... }:

{
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      gutenprint
      hplip
    ];
  };

  # Graphical printer setup.
  services.system-config-printer.enable = true;
}
