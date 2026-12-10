# Noctalia settings. The TOML export lives next to this file.
{ ... }:

{
  programs.noctalia = {
    enable = true;
    settings = ./Noctalia/Configuration.toml;
  };
}
