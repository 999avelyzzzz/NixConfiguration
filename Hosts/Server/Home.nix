{
  imports = [
    ./Home/Bash.nix
    ./Home/Fastfetch.nix
    ./Home/Git.nix
    ./Home/Neovim.nix
    ./Home/Npm.nix
    ./Home/Zsh.nix
  ];

  home = {
    username = "denis";
    homeDirectory = "/home/denis";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}

