{
  programs.bash = {
    enable = true;

    shellAliases = {
      "nixe" = "sudo nix-collect-garbage -d; sudo nixos-rebuild switch --flake ~/NixConfiguration#Server";
      "nixr" = "sudo nixos-rebuild switch --flake ~/NixConfiguration#Server";
    };

    initExtra = ''
      nixu() {
        local current_dir=$(pwd)
        cd ~/NixConfiguration
        sudo nix flake update
        sudo nixos-rebuild switch --flake ~/NixConfiguration#Server
        cd "$current_dir"
      }

      ${builtins.readFile ./Container.sh}
    '';
  };
}
