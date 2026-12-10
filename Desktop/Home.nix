# Home Manager entry point for denis.
{ inputs, ... }:

{
  imports = [
    # Flake modules
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.nixcord.homeModules.nixcord
    inputs.umbriel.homeModules.default
    inputs.luciole.homeModules.default
    inputs.sonora.homeModules.default
    inputs.cursor.homeManagerModules.default

    # Local modules
    ./Modules/Home/Apps/Discord.nix
    ./Modules/Home/Apps/Foot.nix
    ./Modules/Home/Apps/Packages.nix
    ./Modules/Home/Apps/Spicetify.nix
    ./Modules/Home/Desktop/Browser.nix
    ./Modules/Home/Desktop/ContentManager.nix
    ./Modules/Home/Desktop/Cursor.nix
    ./Modules/Home/Desktop/Gtk.nix
    ./Modules/Home/Desktop/Luciole.nix
    ./Modules/Home/Desktop/Noctalia.nix
    ./Modules/Home/Desktop/Umbriel.nix
    ./Modules/Home/Development/Git.nix
    ./Modules/Home/Development/Neovim.nix
    ./Modules/Home/Shell/Bash.nix
    ./Modules/Home/Shell/Environment.nix
  ];

  home = {
    username = "denis";
    homeDirectory = "/home/denis";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
