# Extra user packages.
{ config, lib, pkgs, ... }:

{
  # The file manager (Skwir) is declared in Skwir.nix.
  home.packages = [ pkgs.spotatui ];

  programs.sonora = {
    enable = true;
    settings = {
      appearance = {
        theme = "noctalia";
        adaptive_theme = false;
      };
    };
  };

  # Mandara's Sonora template still edits settings.json, but Sonora 0.55
  # reads settings.toml. Keep a small settings.json so the template hook
  # succeeds; Sonora ignores it because settings.toml already exists.
  home.activation.mandaraSonoraCompat = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    compat="${config.xdg.configHome}/sonora/settings.json"
    if [ ! -e "$compat" ]; then
      run mkdir -p "$(dirname "$compat")"
      run ${pkgs.coreutils}/bin/install -Dm644 /dev/stdin "$compat" <<'EOF'
    {"appearance":{"theme":"noctalia","adaptive_theme":false}}
    EOF
    fi
  '';
}
