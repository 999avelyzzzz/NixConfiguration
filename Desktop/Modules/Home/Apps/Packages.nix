# Extra user packages.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    supertuxkart
    epic-games-launcher
  ];

  programs.sonora.enable = true;
}
