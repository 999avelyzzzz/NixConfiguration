# Mandara Shell (Rust): user service and config.
# Studio owns config.toml (it is not managed by Home Manager, so its edits persist).
{ config, lib, ... }:

let
  repoConfig = "${config.home.homeDirectory}/NixConfiguration/Hosts/Desktop/Home/Desktop/Mandara/config.toml";
  userConfig = "${config.home.homeDirectory}/.config/mandara/config.toml";
in
{
  programs.mandara = {
    enable = true;

    # Niri starts graphical-session.target and passes the Wayland and Niri IPC
    # environment to the systemd user manager, so Mandara starts with the session.
    systemd.enable = true;
  };

  # Keep the baseline config in the repository, but let Studio own the live file.
  # Managing it as a Home Manager file makes Mandara treat it as read-only.
  home.activation.mandaraConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$(dirname "${userConfig}")"
    if [ ! -e "${userConfig}" ] || [ -L "${userConfig}" ]; then
      if [ -f "${repoConfig}" ]; then
        cp -f "${repoConfig}" "${userConfig}"
        chmod 600 "${userConfig}"
      fi
    elif [ -f "${userConfig}" ]; then
      cp -f "${userConfig}" "${repoConfig}"
    fi
  '';
}
