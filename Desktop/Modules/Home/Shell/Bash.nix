# Merge of both bash setups, with .nix* aliases and functions.
{ pkgs, ... }:

let
  repo = "$HOME/NixConfiguration";
in
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    historySize = 100000;
    historyFileSize = 200000;
    historyControl = [ "ignoreboth" "erasedups" ];
    historyIgnore = [ "ls" "cd" "exit" "clear" "pwd" ];

    shellAliases = {
      # Edit the dotfiles.
      ".nix" = "cd ~/NixConfiguration";
      ".nix-packages" = "nvim ~/NixConfiguration/Desktop/Modules/Home/Apps/Packages.nix";
      ".nix-config" = "nvim ~/NixConfiguration/Desktop/Configuration.nix";
      ".nix-home" = "nvim ~/NixConfiguration/Desktop/Home.nix";
      ".nix-boot" = "nvim ~/NixConfiguration/Desktop/Modules/System/Boot.nix";
      ".nix-kernel" = "nvim ~/NixConfiguration/Desktop/Modules/System/Kernel.nix";

      # Safe garbage collection. It keeps the last 14 days.
      ".nix-collect" = "sudo nix-collect-garbage -d";
      ".nix-optimise" = "nix-store --optimise";

      # Save the noctalia settings back into the repo.
      ".noctalia-update" = "rm -f ~/NixConfiguration/Desktop/Modules/Home/Desktop/Noctalia/Configuration.toml; noctalia config export full >> ~/NixConfiguration/Desktop/Modules/Home/Desktop/Noctalia/Configuration.toml";

      # System helpers.
      ".nix-logs" = "journalctl -p 3 -xb";
      ".handbrake-log" = "journalctl -u oddor-handbrake -f";
    };

    initExtra = ''
      # Rebuild the system with the current files.
      .nix-rebuild() {
        local current_dir="$(pwd)"
        cd ${repo}
        sudo nixos-rebuild switch --flake ${repo}#Desktop
        cd "$current_dir"
      }

      # Check the config without touching the running system.
      .nix-check() {
        local current_dir="$(pwd)"
        cd ${repo}
        sudo nixos-rebuild dry-build --flake ${repo}#Desktop
        cd "$current_dir"
      }

      # Update every flake input, then rebuild.
      .nix-upgrade() {
        local current_dir="$(pwd)"
        cd ${repo}
        sudo nix flake update
        sudo nixos-rebuild switch --flake ${repo}#Desktop
        cd "$current_dir"
      }

      # Stage the changes, then rebuild.
      .nix-reload() {
        local current_dir="$(pwd)"
        cd ${repo}
        git add .
        sudo nixos-rebuild switch --flake ${repo}#Desktop
        cd "$current_dir"
      }

      # Commit and push. First argument is the message.
      .nix-push() {
        local msg="''${1:-latest}"
        (cd ${repo} && git add . && git commit -m "$msg" && git push)
      }

      # History and completion quality of life.
      shopt -s histappend checkwinsize cdspell dirspell globstar
      bind 'set completion-ignore-case on'
      bind 'set show-all-if-ambiguous on'

      export PATH="$HOME/.local/bin:$PATH"

      PS1='\[\e[38;5;39m\] \[\e[38;5;75m\]~ \[\e[38;5;213m\]''${USER^}\[\e[38;5;75m\] in \[\e[38;5;123m\]\w \[\e[38;5;213m\]➜ \[\e[0m\]'
    '';
  };
}
