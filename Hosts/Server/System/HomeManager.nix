{ inputs, ... }:

{
  home-manager = {
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.denis = ../Home.nix;
  };
}
