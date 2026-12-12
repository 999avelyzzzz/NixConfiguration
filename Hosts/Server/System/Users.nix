{ pkgs, ... }:

{
  programs.zsh.enable = true;

  users.users."denis" = {
    isNormalUser = true;
    description = "Denis";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "smb-shared" ]; 
  };

  # Il comando "container" gestisce i container senza chiedere la password.
  # Vale solo per le unità podman e per podman stesso.
  security.sudo.extraRules = [
    {
      users = [ "denis" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/systemctl start podman-*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl stop podman-*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl restart podman-*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl reset-failed podman-*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/podman start *";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/podman stop *";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/podman restart *";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/podman logs *";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/podman ps *";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
