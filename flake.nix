{
  description = "Denis' NixOS Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs?ref=nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    nixcord.url = "github:4evy/nixcord";

    mandara = {
      url = "github:theHamdiz/mandara";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    skwir = {
      url = "github:skwir-org/skwir";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sonora.url = "github:sonorahq/sonora/stable";

    sops-nix.url = "github:Mic92/sops-nix";

    cachyos.url = "github:xddxdd/nix-cachyos-kernel";

    cursor = {
      url = "github:999avelyzzzz/thedot-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pengvin = {
      url = "git+https://iris.radicle.network/z2K8fticzSEZb5PF9YDFk2GHY3V3b.git?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, nixpkgs-stable, cachyos, cursor, ... }: {
    nixosConfigurations.Desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        { nixpkgs.overlays = [ cachyos.overlays.pinned cursor.overlays.default ]; }
        ./Hosts/Desktop/Default.nix
      ];
    };

    nixosConfigurations.Server = nixpkgs-stable.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./Hosts/Server/Default.nix
      ];
    };
  };
}
