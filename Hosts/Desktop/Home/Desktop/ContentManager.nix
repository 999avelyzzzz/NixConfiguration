# Assetto Corsa Content Manager URL handler.
# acmanager / acstuff / nohesi links open the game through Steam.
{ pkgs, ... }:

let
  cmUrlHandler = pkgs.writeShellScriptBin "cm-url-handler" ''
    URL="$1"

    if pgrep -f -i "AssettoCorsa\.exe" > /dev/null || pgrep -f -i "ORIG\.exe" > /dev/null; then
        pkill -f -i "AssettoCorsa\.exe" || true
        pkill -f -i "ORIG\.exe" || true
        sleep 2
    fi

    ${pkgs.steam}/bin/steam -applaunch 244210 "$URL" &
  '';
in
{
  xdg.desktopEntries."content-manager-url-handler" = {
    name = "Content Manager";
    exec = "${cmUrlHandler}/bin/cm-url-handler %u";
    type = "Application";
    terminal = false;
    noDisplay = true;
    mimeType = [
      "x-scheme-handler/acmanager"
      "x-scheme-handler/acstuff"
      "x-scheme-handler/nohesi"
    ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/acmanager" = "content-manager-url-handler.desktop";
      "x-scheme-handler/acstuff" = "content-manager-url-handler.desktop";
      "x-scheme-handler/nohesi" = "content-manager-url-handler.desktop";
    };
  };

  home.packages = [ cmUrlHandler ];
}
