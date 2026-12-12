# Luciole file manager settings.
{ ... }:

{
  programs.luciole = {
    enable = true;
    settings = {
      schema_version = 1;

      browser = {
        always_show_status_bar = true;
        always_show_tab_bar = false;
        background_opacity = 0.85;
        center_tabs = true;
        chooser_show_hidden = true;
        chooser_show_preview = true;
        density = "comfortable";
        show_close_buttons = false;
        show_hidden = false;
        show_network = false;
        show_preview = false;
        show_recent = false;
        thumbnail_policy = "all";
      };
    };
  };
}
