# Home Manager entry point for denis.
{ inputs, ... }:

{
  imports = [
    # Flake modules
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.nixcord.homeModules.nixcord
    inputs.mandara.homeModules.default
    inputs.sonora.homeModules.default
    inputs.skwir.homeManagerModules.default

    # Local modules
    ./Home/Apps/Btop.nix
    ./Home/Apps/Discord.nix
    ./Home/Apps/Fastfetch.nix
    ./Home/Apps/Foot.nix
    ./Home/Apps/Packages.nix
    ./Home/Apps/Spicetify.nix
    ./Home/Apps/Skwir.nix
    ./Home/Apps/Tmux.nix
    ./Home/Desktop/Browser.nix
    ./Home/Desktop/Gtk.nix
    ./Home/Desktop/Niri.nix
    ./Home/Desktop/Mandara.nix
    ./Home/Development/Git.nix
    ./Home/Development/Neovim.nix
    ./Home/Shell/Environment.nix
    ./Home/Shell/Zsh.nix
  ];

  home = {
    username = "denis";
    homeDirectory = "/home/denis";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
