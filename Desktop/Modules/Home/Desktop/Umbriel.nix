# Umbriel compositor: outputs, keybinds, layout and rules.
{ ... }:

{
  programs.umbriel = {
    enable = true;
    settings = {
      include = {
        files = [ ];
        optional.files = [ "noctalia.toml" ];
      };

      general = {
        autostart = [ "noctalia" ];
        xwayland = true;
      };

      output = {
        DP-1 = {
          mode = "1920x1080@200";
          position = [ 0 0 ];
          scale = 1;
        };
        HDMI-A-1 = {
          mode = "1920x1080@144";
          position = [ 1920 (-80) ];
          scale = 1;
        };
      };

      appearance.blur.radius = 8;

      input = {
        keyboard = {
          layout = "it";
          numlock_toggle = true;
        };
        focus.follows_mouse = "always";
      };

      keybinds = {
        "Mod+T" = { action = "spawn foot"; repeat = false; };
        "Mod+E" = { action = "spawn luciole"; repeat = false; };
        "Mod" = "spawn noctalia msg panel-toggle launcher";
        "Mod+W" = "spawn noctalia msg panel-open wallpaper";
        "Mod+C" = { action = "window-close"; repeat = false; };
        "Mod+M" = "session-quit";
        "Mod+Shift+S" = { action = "spawn noctalia msg screenshot-region"; repeat = false; };
        "Mod+Shift+Escape" = {
          action = "shortcuts-inhibit-toggle";
          allow_when_inhibited = true;
          repeat = false;
        };

        "XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up"; allow_when_locked = true; };
        "XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down"; allow_when_locked = true; };
        "XF86AudioMute" = { action = "spawn noctalia msg volume-mute"; allow_when_locked = true; repeat = false; };
        "XF86AudioPlay" = { action = "spawn noctalia msg media toggle"; allow_when_locked = true; repeat = false; };
        "XF86AudioNext" = { action = "spawn noctalia msg media next"; allow_when_locked = true; };
        "XF86AudioPrev" = { action = "spawn noctalia msg media previous"; allow_when_locked = true; };
        "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up"; allow_when_locked = true; };
        "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down"; allow_when_locked = true; };

        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";

        "Mod+Shift+Left" = "column-move-left";
        "Mod+Shift+Down" = "window-move-down";
        "Mod+Shift+Up" = "window-move-up";
        "Mod+Shift+Right" = "column-move-right";

        "Mod+S" = { action = "window-toggle-floating"; repeat = false; };
        "Mod+F" = { action = "window-toggle-fullscreen"; repeat = false; };
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Shift+R" = "window-cycle-primary-extent-back";
        "Mod+Comma" = "window-consume-left";
        "Mod+Period" = "window-consume-right";
        "Mod+Ctrl+Comma" = "window-consume-from-left";
        "Mod+Ctrl+Period" = "window-consume-from-right";
        "Mod+WheelUp" = "window-focus-left";
        "Mod+WheelDown" = "window-focus-right";
        "Mod+Space" = { action = "overview-toggle"; repeat = false; };

        "Mod+1" = "workspace-switch 1";
        "Mod+2" = "workspace-switch 2";
        "Mod+3" = "workspace-switch 3";
        "Mod+4" = "workspace-switch 4";
        "Mod+5" = "workspace-switch 5";
        "Mod+6" = "workspace-switch 6";
        "Mod+7" = "workspace-switch 7";
        "Mod+8" = "workspace-switch 8";
        "Mod+9" = "workspace-switch 9";

        "Mod+Shift+1" = "window-move-to-workspace 1";
        "Mod+Shift+2" = "window-move-to-workspace 2";
        "Mod+Shift+3" = "window-move-to-workspace 3";
        "Mod+Shift+4" = "window-move-to-workspace 4";
        "Mod+Shift+5" = "window-move-to-workspace 5";
        "Mod+Shift+6" = "window-move-to-workspace 6";
        "Mod+Shift+7" = "window-move-to-workspace 7";
        "Mod+Shift+8" = "window-move-to-workspace 8";
        "Mod+Shift+9" = "window-move-to-workspace 9";
      };

      layout = {
        mode = "dwindle";
        gap = 15;
        extent_presets = [ 0.333 0.5 0.667 ];
        scrolling.default_extent_fraction = 0.5;
      };

      window_rule = [
        { blur = true; }
        {
          match.app_id = "^dev.noctalia.Noctalia$";
          default_floating = true;
          default_floating_size_px = { width = 1020; height = 900; };
        }
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = { width = 800; height = 600; };
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_maximize = false;
          default_position = { x = 20; y = 20; anchor = "bottom_right"; };
        }
        {
          match.title = "^notificationtoasts_.+_desktop";
          default_position = { x = 0; y = 0; anchor = "bottom_right"; };
          default_focused = false;
          default_pinned = true;
        }
        {
          match.app_id = "^steam_app_.*$";
          confine_pointer = true;
        }
      ];

      layer_rule = [
        {
          match.namespace = ''^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^"]*)$'';
          blur = true;
          blur_ignore_alpha = 0.5;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];

      hot_corners.top_left = {
        enabled = true;
        delay_ms = 500;
        action = "overview-open";
      };
    };
  };
}
