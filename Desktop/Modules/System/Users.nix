# The main user account.
{ pkgs, ... }:

{
  # zsh for the interactive shell.
  programs.zsh.enable = true;

  users.users.denis = {
    isNormalUser = true;
    description = "Denis";
    shell = pkgs.zsh;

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
