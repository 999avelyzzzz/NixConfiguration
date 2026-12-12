# Fastfetch: minimal layout with Nerd Font icons. Static purple palette
# (no colour generation on the server).
{ pkgs, ... }:

let
  script = ''
    set -eu

    cache="''${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch"
    mkdir -p "$cache"

    # Static purple palette (no colour generation on the server).
    primary="#cba6f7"
    primary_container="#9370db"
    secondary="#d8a6ff"
    error="#f38ba8"
    dim="#a6adc8"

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
