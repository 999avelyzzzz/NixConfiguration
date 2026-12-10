# User side of the browser: default handlers for web links and pages.
{ ... }:

{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "waterfox.desktop";
      "application/xhtml+xml" = "waterfox.desktop";
      "application/xml" = "waterfox.desktop";
      "x-scheme-handler/http" = "waterfox.desktop";
      "x-scheme-handler/https" = "waterfox.desktop";
      "x-scheme-handler/about" = "waterfox.desktop";
      "x-scheme-handler/unknown" = "waterfox.desktop";
      "x-scheme-handler/ftp" = "waterfox.desktop";
      "x-scheme-handler/mailto" = "waterfox.desktop";
    };
  };

  home.sessionVariables.BROWSER = "waterfox";
}
