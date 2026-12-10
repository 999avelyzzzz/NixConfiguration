# Steam, Proton, gamemode and gamescope.
{ pkgs, ... }:

{
  programs = {
    gamemode.enable = true;

    gamescope = {
      enable = true;
      capSysNice = false;
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      protontricks.enable = true;

      # proton-ge-bin tracks the latest GE-Proton in nixpkgs.
      # To pin one exact build, add a custom derivation to this list.
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
  };

  # udev rules and kernel support for gamepads and VR headsets.
  hardware.steam-hardware.enable = true;

  # Steam link and Remote Play.
  networking.firewall.allowedTCPPorts = [ 27036 27037 ];
  networking.firewall.allowedUDPPorts = [ 27031 27032 27036 ];
}
