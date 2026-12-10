# The main user account.
{ pkgs, ... }:

{
  users.users.denis = {
    isNormalUser = true;
    description = "Denis";
    shell = pkgs.bash;

    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "i2c"
      "video"
      "audio"
      "lp"
      "scanner"
      "plugdev"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
