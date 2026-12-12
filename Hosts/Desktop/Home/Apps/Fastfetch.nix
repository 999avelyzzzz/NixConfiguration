# Fastfetch: minimal layout with Nerd Font icons. The colours come from the
# Noctalia palette in ~/.config/luciole/colors.toml, so the output follows
# the wallpaper.
{ pkgs, ... }:

let
  script = ''
    set -eu

    palette="''${XDG_CONFIG_HOME:-$HOME/.config}/luciole/colors.toml"
    cache="''${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch"
    mkdir -p "$cache"

    # Fallback colours, used only if the palette file is missing.
    primary="#92bcc5"
    primary_container="#336772"
    secondary="#97a5c0"
    error="#fd4663"
    dim="#afb5b6"

    if [ -r "$palette" ]; then
      # Read the top [colors] block only. [dark] and [light] come after it.
      while IFS='=' read -r key value; do
        case "$key" in
          "[dark]"*|"[light]"*) break ;;
        esac
        key="''${key// /}"
        value="''${value// /}"
        value="''${value//\"/}"
        [ -n "$value" ] || continue
        case "$key" in
          primary) primary="$value" ;;
          primary_container) primary_container="$value" ;;
          secondary) secondary="$value" ;;
          error) error="$value" ;;
          on_surface_variant) dim="$value" ;;
        esac
      done < "$palette"
    fi

    # Shades of primary for the logo. One colour alone would look flat.
    shade() {
      local r=$((16#''${1:1:2})) g=$((16#''${1:3:2})) b=$((16#''${1:5:2}))
      r=$((r * $2 / 100))
      g=$((g * $2 / 100))
      b=$((b * $2 / 100))
      printf '#%02x%02x%02x' "$r" "$g" "$b"
    }

    l1="$primary"
    l2="$(shade "$primary" 85)"
    l3="$(shade "$primary" 70)"
    l4="$(shade "$primary" 55)"
    l5="$(shade "$primary" 40)"
    l6="$(shade "$primary" 30)"

    # Title: user icon and name | host icon and hostname. Same colour.
    pr=$((16#''${primary:1:2}))
    pg=$((16#''${primary:3:2}))
    pb=$((16#''${primary:5:2}))
    user="$(id -un)"
    host="$(hostname)"
    title='\u001b[38;2;'"$pr"';'"$pg"';'"$pb"'m\uf007  '"$user"' | \uf108  '"$host"'\u001b[0m'

    cat > "$cache/config.jsonc" <<EOF
    {
      "logo": {
        "source": "nixos_small",
        "padding": { "top": 1, "right": 4 },
        "color": {
          "1": "$l1",
          "2": "$l2",
          "3": "$l3",
          "4": "$l4",
          "5": "$l5",
          "6": "$l6"
        }
      },
      "display": {
        "separator": "  ",
        "color": {
          "keys": "$primary"
        },
        "percent": {
          "color": { "green": "$secondary", "yellow": "$dim", "red": "$error" }
        }
      },
      "modules": [
        { "type": "custom", "format": "$title" },
        { "type": "separator", "string": "─" },
        "os",
        "kernel",
        "wm",
        "shell",
        "uptime",
        "packages",
        "break",
        "cpu",
        "gpu",
        "memory",
        "break",
        { "type": "media", "format": "{title} - {artist} - {progress} [{status}]" }
      ]
    }
    EOF

    # Use our config, unless the caller gives a config of its own.
    for arg in "$@"; do
      case "$arg" in
        -c|--config|--config=*|-c*) exec ${pkgs.fastfetch}/bin/fastfetch --key-type icon "$@" ;;
      esac
    done

    exec ${pkgs.fastfetch}/bin/fastfetch --key-type icon -c "$cache/config.jsonc" "$@"
  '';
in
{
  # This wrapper replaces the plain fastfetch, so the colours are always fresh.
  # ~/.local/bin comes first in PATH.
  home.file.".local/bin/fastfetch" = {
    executable = true;
    text = script;
  };
}
