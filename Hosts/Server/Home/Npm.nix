{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    nodejs # include npm
  ];

  home.file.".npmrc".text = ''
    prefix=${config.home.homeDirectory}/.npm-global
  '';

  home.sessionPath = [
    "${config.home.homeDirectory}/.npm-global/bin"
  ];
}
