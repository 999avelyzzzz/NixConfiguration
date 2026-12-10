{
  description = "Denis's NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    nixcord.url = "github:4evy/nixcord";

    luciole.url = "github:noctalia-dev/luciole";

    umbriel.url = "github:noctalia-dev/umbriel";

    waterfox.url = "github:5aether/waterfox-flake";

    sonora.url = "github:sonorahq/sonora/stable";

    cachyos.url = "github:xddxdd/nix-cachyos-kernel";

    # Standalone cursor theme flake, kept in ./Cursor.
    # After you push that folder to GitHub, change the url to "github:USER/Cursor".
    cursor = {
      url = "github:999avelyzzzz/thedot-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, cachyos, cursor, ... }: {
    nixosConfigurations.Desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        { nixpkgs.overlays = [ cachyos.overlays.pinned cursor.overlays.default ]; }
        ./Desktop/Configuration.nix
      ];
    };
  };
}
