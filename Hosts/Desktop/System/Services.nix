# Desktop services: disks, file access and background helpers.
{ ... }:

{
  services = {
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # Let the user mount removable disks without a password.
  security.polkit.enable = true;
}
