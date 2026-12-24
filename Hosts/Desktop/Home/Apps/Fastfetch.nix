# Fastfetch: minimal layout, Nerd Font icons and colors from Mandara's template.
{ config, pkgs, ... }:

let
  repoConfig = "${config.home.homeDirectory}/NixConfiguration/Hosts/Desktop/Home/Apps/Fastfetch/config.jsonc";

  script = ''
    set -eu

    cache="''${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch"
    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch"
    config_file="$config_dir/config.jsonc"
    jq="${pkgs.jq}/bin/jq"

    # Use our config, unless the caller gives a config of its own.
    for arg in "$@"; do
      case "$arg" in
        -c|--config|--config=*|-c*) exec ${pkgs.fastfetch}/bin/fastfetch --key-type icon "$@";;
      esac
    done

    mkdir -p "$cache"

    if [ ! -f "$config_file" ]; then
      exec ${pkgs.fastfetch}/bin/fastfetch --key-type icon "$@"
    fi

    # Mandara updates config.jsonc with the current theme colors.
    primary="$("$jq" -r '.display.color.keys // "#ffb1c0"' "$config_file")"

    shade() {
      local r=$((16#''${1:1:2})) g=$((16#''${1:3:2})) b=$((16#''${1:5:2}))
      r=$((r * $2 / 100))
      g=$((g * $2 / 100))
      b=$((b * $2 / 100))
      printf '#%02x%02x%02x' "$r" "$g" "$b"
    }

    l1="$("$jq" -r '.logo.color."1" // "#ffb693"' "$config_file")"
    l2="$(shade "$l1" 85)"
    l3="$(shade "$l1" 70)"
    l4="$(shade "$l1" 55)"
    l5="$(shade "$l1" 40)"
    l6="$(shade "$l1" 30)"

    # Title: user icon and name | host icon and hostname. Same colour.
    pr=$((16#''${primary:1:2}))
    pg=$((16#''${primary:3:2}))
    pb=$((16#''${primary:5:2}))
    user="$(id -un)"
    host="$(hostname)"
    printf -v title '\u001b[38;2;%s;%s;%sm\uf007  %s | \uf108  %s\u001b[0m' "$pr" "$pg" "$pb" "$user" "$host"

    "$jq" \
      --arg title "$title" \
      --arg l2 "$l2" --arg l3 "$l3" --arg l4 "$l4" --arg l5 "$l5" --arg l6 "$l6" \
      '.modules[0] = { "type": "custom", "format": $title }
       | .logo.color = ((.logo.color // {}) + { "2": $l2, "3": $l3, "4": $l4, "5": $l5, "6": $l6 })' \
      "$config_file" > "$cache/config.jsonc"

    exec ${pkgs.fastfetch}/bin/fastfetch --key-type icon -c "$cache/config.jsonc" "$@"
  '';
in
{
  # Mandara writes the theme colors into this file, so keep it in the dotfiles
  # repository and link it out of the store to stay writable.
  xdg.configFile."fastfetch/config.jsonc".source =
    config.lib.file.mkOutOfStoreSymlink repoConfig;

  # This wrapper adds the dynamic title and the logo shades on top of that config.
  # ~/.local/bin comes first in PATH.
  home.file.".local/bin/fastfetch" = {
    executable = true;
    text = script;
  };
}
