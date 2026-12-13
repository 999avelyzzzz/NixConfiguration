{ config, pkgs, ... }:

let
  millenniumConfig = {
    general = {
      accentColor = "DEFAULT_ACCENT_COLOR";
      checkForMillenniumUpdates = true;
      checkForPluginAndThemeUpdates = true;
      injectCSS = true;
      injectJavascript = true;
      millenniumUpdateChannel = "stable";
      onMillenniumUpdate = 1;
      shouldShowThemePluginUpdateNotifications = true;
    };
    misc = {
      hasShownWelcomeModal = true;
    };
    network = {
      proxy = "";
      proxyPassword = "";
      proxyUsername = "";
    };
    notifications = {
      showNotifications = true;
      showPluginNotifications = true;
      showUpdateNotifications = true;
    };
    themes = {
      activeTheme = "Material-Theme";
      allowedScripts = true;
      allowedStyles = true;
      conditions = {
        "Material-Theme" = {
          " - Show Balance in menu after Hover?" = "yes";
          " - Show Balance near name after hover?" = "yes";
          " - Show Name in account change after Hover?" = "yes";
          " - Show Name in menu after Hover?" = "yes";
          "Account Balance in Menu" = "Show";
          "Account Balance near Account Name" = "Show";
          "Account Name in Account Change" = "Show";
          "Account Name in Menu" = "Show";
          "Achievements Icons Shape" = "Square";
          "Animations" = "Disabled";
          "Appearance" = "Dark";
          "Background Opacity Slider" = "100";
          "Background Opacity Toggle" = "no";
          "Badges for Contributors" = "yes";
          "Big Game Card Hover Animation" = "Default";
          "Big Picture Mode Bottom Bar Style" = "Default";
          "Blur" = "Enabled";
          "Blur Matured Content" = "yes";
          "Bottom Bar Style" = "Floating";
          "Chat Animations" = "no";
          "Color" = "Matugen";
          "Custom/Dynamic Color Generation Style" = "Vibrant";
          "Disable Max Hero Image Size" = "no";
          "Experimental Settings Variant" = "yes";
          "Font" = "Default";
          "Game Card Hover Animation" = "Default";
          "Game Icons Shape" = "Square";
          "Groups/Curators Picture Shape" = "Square";
          "Hide Activity Posting" = "yes";
          "Hide Add Shelf" = "yes";
          "Hide Big Picture Mode Button" = "yes";
          "Hide Broadcasting Containers" = "no";
          "Hide Left Sidebar" = "no";
          "Hide News Button" = "yes";
          "Hide Notifications Button" = "no";
          "Hide Scrollbar" = "yes";
          "Hide URL Bar" = "no";
          "Hide Window Control Buttons" = "yes";
          "Icons" = "Default";
          "Library Slide In Animation" = "no";
          "Loading Style" = "Color Scheme";
          "Market History Balance Indication" = "no";
          "Menu Style" = "Baseline";
          "Online Indicator" = "Alternative";
          "Online Status Color" = "50";
          "Profile Force Default Theme" = "no";
          "Profile Picture Shape" = "Square";
          "Profile VAC-Ban Visibility" = "Show";
          "Rare Achievements based on Source Color" = "yes";
          "Remove Shiny Effect" = "yes";
          "Ripple Effect" = "no";
          "Store Cash Related based on Source Color" = "yes";
          "Store Header Always Visible" = "yes";
          "Swap Dialog Buttons" = "yes";
          "Toolbar Account" = "Default";
          "Toolbar Icon" = "Steam";
          "Toolbar Title" = "Only Icon";
          "Toolbar Title Based on Icon" = "yes";
          "Use Experimental Features" = "no";
          "Use Modifications File" = "no";
          "What's New" = "Compact";
        };
      };
      themeColors = {
        "Material-Theme" = {
          "--custom-accent-color" = "#4CB4FF";
        };
      };
    };
  };
in
{
  home.packages = [ pkgs.git ];

  xdg.configFile."millennium/config.json".text = builtins.toJSON millenniumConfig;

  home.activation.syncMaterialTheme = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    THEME_DIR="$HOME/.local/share/millennium/themes/Material-Theme"
    REPO_URL="https://github.com/kuska1/Material-Theme.git"

    mkdir -p "$(dirname "$THEME_DIR")"

    if [ -d "$THEME_DIR/.git" ]; then
      ${pkgs.git}/bin/git -C "$THEME_DIR" pull --ff-only || true
    else
      rm -rf "$THEME_DIR"
      ${pkgs.git}/bin/git clone --depth 1 "$REPO_URL" "$THEME_DIR" || true
    fi
  '';
}
