# Home Manager entry point for denis.
{ inputs, ... }:

{
  imports = [
    # Flake modules
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.nixcord.homeModules.nixcord
    inputs.luciole.homeModules.default
    inputs.sonora.homeModules.default
    inputs.cursor.homeManagerModules.default

    # Local modules
    ./Home/Apps/Discord.nix
    ./Home/Apps/Fastfetch.nix
    ./Home/Apps/Foot.nix
    ./Home/Apps/Millennium.nix
    ./Home/Apps/Packages.nix
    ./Home/Apps/Spicetify.nix
    ./Home/Desktop/Browser.nix
    ./Home/Desktop/ContentManager.nix
    ./Home/Desktop/Gtk.nix
    ./Home/Desktop/Hyprland.nix
    ./Home/Desktop/Luciole.nix
    ./Home/Desktop/Noctalia.nix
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
