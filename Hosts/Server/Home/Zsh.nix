let
  repo = "$HOME/NixConfiguration";
in
{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 100000;
      save = 200000;
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
      path = "$HOME/.zsh_history";
    };

    setOptions = [
      "AUTO_CD"
      "EXTENDED_GLOB"
      "INTERACTIVE_COMMENTS"
      "NO_BEEP"
      "HIST_VERIFY"
      "COMPLETE_IN_WORD"
    ];

    shellAliases = {
      "ls" = "eza --icons --group-directories-first";
      "ll" = "eza -l --icons --group-directories-first";
      "la" = "eza -la --icons --group-directories-first";
      "tree" = "eza --tree --icons";
      "cat" = "bat";

      ".config" = "nvim ${repo}/Hosts/Server/Default.nix";
      ".home" = "nvim ${repo}/Hosts/Server/Home.nix";
      ".packages" = "nvim ${repo}/Hosts/Server/System/Packages.nix";
      ".collect" = "sudo nix-collect-garbage -d; sudo nixos-rebuild switch --flake \"${repo}#Server\"";
      ".optimise" = "nix-store --optimise";
      ".logs" = "journalctl -p 3 -xb";
      ".all" = "(cd ${repo} && sudo nix flake update && sudo nixos-rebuild switch --flake \"${repo}#Server\" && sudo nix-collect-garbage -d && sudo nix-store --optimise)";
    };

    initContent = ''
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' menu select
      zstyle ':completion:*' use-cache on
      zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"

      bindkey '^A' beginning-of-line
      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word
      # Ctrl+Backspace deletes the word on the left, Ctrl+Delete the word
      # on the right. Foot sends ^H and CSI 3;5~.
      bindkey '^H' backward-kill-word
      bindkey '^[[3;5~' kill-word

      .update() {
        local current_dir=$(pwd)
        cd ${repo}
        sudo nix flake update
        sudo nixos-rebuild switch --flake "${repo}#Server"
        cd "$current_dir"
      }

      .rebuild() {
        local current_dir=$(pwd)
        cd ${repo}
        git add .
        sudo nixos-rebuild switch --flake "${repo}#Server"
        cd "$current_dir"
      }

      .push() {
        local msg="''${1:-.}"
        (cd ${repo} && git add . && git commit -m "$msg" && git push)
      }

      ${builtins.readFile ./Container.sh}

      export PATH="$HOME/.local/bin:$PATH"

      typeset -g _nc_accent="#cba6f7"
      typeset -g _nc_path="#9370db"
      typeset -g _nc_git="#d8a6ff"
      typeset -g _nc_err="#f38ba8"
      typeset -g _nc_dim="#a6adc8"

      _nc_glyph=$'\uf313'

      autoload -Uz add-zsh-hook vcs_info
      _nc_precmd() {
        local _status=$?
        PROMPT="%F{''${_nc_accent}}''${_nc_glyph}  %F{''${_nc_path}}%~ %F{''${_nc_accent}}❯%f "
        PROMPT2="%F{''${_nc_dim}}❯%f "
        zstyle ':vcs_info:git:*' formats " %F{''${_nc_git}}%b%f"
        vcs_info
        RPROMPT="''${vcs_info_msg_0_}"
        (( _status )) && RPROMPT+=" %F{''${_nc_err}}''${_status}%f"
      }
      add-zsh-hook precmd _nc_precmd
    '';
  };
}
