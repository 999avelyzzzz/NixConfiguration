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

      ".config" = "nvim ${repo}/Hosts/Desktop/Default.nix";
      ".home" = "nvim ${repo}/Hosts/Desktop/Home.nix";
      ".packages" = "nvim ${repo}/Hosts/Desktop/System/Packages.nix";
      ".collect" = "sudo nix-collect-garbage -d; sudo nixos-rebuild switch --flake \"${repo}#Desktop\"";
      ".noctalia-update" = "rm -rf ${repo}/Hosts/Desktop/Home/Desktop/Noctalia/Configuration.toml; noctalia config export full >> ${repo}/Hosts/Desktop/Home/Desktop/Noctalia/Configuration.toml";
      ".optimise" = "nix-store --optimise";
      ".logs" = "journalctl -p 3 -xb";
      ".all" = "(cd ${repo} && sudo nix flake update && sudo nixos-rebuild switch --flake \"${repo}#Desktop\" && sudo nix-collect-garbage -d && sudo nix-store --optimise)";
    };

    initContent = ''
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' menu select
      zstyle ':completion:*' use-cache on
      zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"

      clear-screen-and-scrollback() {
        printf '\e[2J\e[3J\e[H'
        zle redisplay
      }
      zle -N clear-screen-and-scrollback
      bindkey '^L' clear-screen-and-scrollback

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
        sudo nixos-rebuild switch --flake "${repo}#Desktop"
        cd "$current_dir"
      }

      .rebuild() {
        local current_dir=$(pwd)
        cd ${repo}
        git add .
        sudo nixos-rebuild switch --flake "${repo}#Desktop"
        cd "$current_dir"
      }
      
      .pull() {
        local current_dir="$PWD"
        cd "${repo}" && git pull
        cd "$current_dir"
      }

      .push() {
        local msg="''${1:-.}"
        (cd ${repo} && git add . && git commit -m "$msg" && git push)
      }

      export PATH="$HOME/.local/bin:$PATH"

      typeset -g _nc_accent="#92bcc5"
      typeset -g _nc_path="#336772"
      typeset -g _nc_git="#97a5c0"
      typeset -g _nc_err="#fd4663"
      typeset -g _nc_dim="#afb5b6"

      _nc_glyph=$'\uf313'

      _nc_colors() {
        local file="$HOME/.config/luciole/colors.toml"
        local key value
        local -A p
        [[ -r $file ]] || return 0
        while IFS='=' read -r key value; do
          [[ $key == \[dark\]* || $key == \[light\]* ]] && break
          key="''${key// /}"
          value="''${value//[\" ]/}"
          [[ -n $value ]] && p[$key]=$value
        done < "$file"
        [[ -n $p[primary] ]] && _nc_accent=$p[primary]
        [[ -n $p[primary_container] ]] && _nc_path=$p[primary_container]
        [[ -n $p[secondary] ]] && _nc_git=$p[secondary]
        [[ -n $p[error] ]] && _nc_err=$p[error]
        [[ -n $p[on_surface_variant] ]] && _nc_dim=$p[on_surface_variant]
      }

      autoload -Uz add-zsh-hook vcs_info
      _nc_precmd() {
        local _status=$?
        _nc_colors
        PROMPT="%F{''${_nc_accent}}''${_nc_glyph}  %F{''${_nc_path}}%~ %F{''${_nc_accent}}❯%f "
        PROMPT2="%F{''${_nc_dim}}❯%f "
        zstyle ':vcs_info:git:*' formats " %F{''${_nc_git}}%b%f"
        vcs_info
        RPROMPT="''${vcs_info_msg_0_}"
        (( _status )) && RPROMPT+=" %F{''${_nc_err}}''${_status}%f"
      }
      add-zsh-hook precmd _nc_precmd

      if [[ -o interactive ]] && command -v fastfetch >/dev/null 2>&1; then
        fastfetch
      fi
    '';
  };
}
