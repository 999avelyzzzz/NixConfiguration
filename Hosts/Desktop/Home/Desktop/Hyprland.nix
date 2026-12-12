# Hyprland: outputs, keybinds, layout and rules.
# Home Manager writes these declarations to ~/.config/hypr/hyprland.lua.
{ lib, ... }:

let
  inherit (lib.generators) mkLuaInline;

  # "mod .. \" + T\"" as a Lua expression.
  keys = combo: mkLuaInline ''mod .. " + ${combo}"'';

  # One hl.bind() call.
  bind = combo: dispatcher: { _args = [ (keys combo) dispatcher ]; };
  bindOpts = combo: dispatcher: opts: { _args = [ (keys combo) dispatcher opts ]; };
  bindRaw = combo: dispatcher: { _args = [ combo dispatcher ]; };
  bindRawOpts = combo: dispatcher: opts: { _args = [ combo dispatcher opts ]; };

  # Noctalia IPC command.
  ipc = command: mkLuaInline ''hl.dsp.exec_cmd(ipc .. " ${command}")'';

  directions = [
    "left"
    "right"
    "up"
    "down"
  ];

  workspaces = lib.range 1 9;
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    package = null;
    portalPackage = null;
    systemd.enable = true;

    extraConfig = ''
      -- Noctalia colors.
      do
        local home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
        local ok, noctalia = pcall(dofile, home .. "/hypr/noctalia.lua")
        if ok and noctalia and noctalia.apply_theme then
          noctalia.apply_theme()
        end
      end
    '';

    settings = {
      mod = {
        _var = "SUPER";
      };
      ipc = {
        _var = "noctalia msg";
      };
      terminal = {
        _var = "foot";
      };
      fileManager = {
        _var = "luciole";
      };

      env = [
        {
          _args = [
            "XCURSOR_SIZE"
            "16"
          ];
        }
        {
          _args = [
            "HYPRCURSOR_SIZE"
            "16"
          ];
        }
        {
          _args = [
            "XCURSOR_THEME"
            "TheDot-Dark"
          ];
        }
        {
          _args = [
            "HYPRCURSOR_THEME"
            "TheDot-Dark"
          ];
        }
      ];

      # DP-2 is the LG ULTRAGEAR (1920x1080@144 is its highest mode).
      monitor = {
        output = "DP-2";
        mode = "1920x1080@144";
        position = "0x0";
        scale = 1;
      };

      config = {
        general = {
          gaps_in = 5;
          gaps_out = 15;
          border_size = 2;
          resize_on_border = false;
          allow_tearing = false;
          layout = "dwindle";
        };

        decoration = {
          rounding = 0;
          rounding_power = 1;
          active_opacity = 1.0;
          inactive_opacity = 1.0;

          shadow = {
            enabled = true;
            range = 12;
            render_power = 3;
          };

          # Wide blur: works on every window, so foot shows it too.
          blur = {
            enabled = true;
            xray = true;
            size = 8;
            passes = 3;
            vibrancy = 0.2;
            new_optimizations = true;
          };
        };

        animations.enabled = false;

        input = {
          kb_layout = "it";
          kb_variant = "us";
          follow_mouse = 1;
          sensitivity = 0;
          accel_profile = "flat";
          touchpad.natural_scroll = true;
        };

        dwindle.preserve_split = true;

        misc = {
          force_default_wallpaper = -1;
          disable_hyprland_logo = true;
        };
      };
      
      # No monitor here, so persistent workspaces fit every output.
      workspace_rule = map (index: {
        workspace = toString index;
        persistent = true;
      }) workspaces;

      window_rule = [
        {
          match.class = "dev.noctalia.Noctalia";
          float = true;
          size = [
            1020
            900
          ];
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          float = true;
        }
      ];

      layer_rule = {
        name = "noctalia";
        match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
        no_anim = true;
        ignore_alpha = 0.5;
        blur = true;
        blur_popups = true;
      };

      on = {
        _args = [
          "hyprland.start"
          (mkLuaInline ''
            function()
              hl.exec_cmd("noctalia")
            end
          '')
        ];
      };

      bind =
        [
          # Applications
          (bind "T" (mkLuaInline "hl.dsp.exec_cmd(terminal)"))
          (bind "E" (mkLuaInline "hl.dsp.exec_cmd(fileManager)"))

          # Noctalia panels
          (bind "Space" (ipc "panel-toggle launcher"))
          (bind "V" (ipc "panel-toggle clipboard"))
          (bind "W" (ipc "panel-toggle control-center"))

          # Windows
          (bind "C" (mkLuaInline "hl.dsp.window.close()"))
          (bind "M" (mkLuaInline "hl.dsp.exit()"))
          (bind "F" (mkLuaInline "hl.dsp.window.fullscreen()"))
          (bind "S" (mkLuaInline "hl.dsp.layout(\"togglesplit\")"))

          # Window width
          (bind "R" (mkLuaInline "hl.dsp.window.resize({ x = 30, y = 0, relative = true })"))
          (bind "SHIFT + R" (mkLuaInline "hl.dsp.window.resize({ x = -30, y = 0, relative = true })"))

          # Workspace scroll
          (bind "mouse_down" (mkLuaInline "hl.dsp.focus({ workspace = \"e+1\" })"))
          (bind "mouse_up" (mkLuaInline "hl.dsp.focus({ workspace = \"e-1\" })"))

          # Screenshot
          (bindRaw "Print" (ipc "screenshot-region"))

          # Media, with the keyboard only
          (bind "Page_Up" (mkLuaInline "hl.dsp.exec_cmd(\"playerctl next\")"))
          (bind "Page_Down" (mkLuaInline "hl.dsp.exec_cmd(\"playerctl previous\")"))
          (bind "Home" (mkLuaInline "hl.dsp.exec_cmd(\"playerctl play-pause\")"))
          (bind "Delete" (mkLuaInline "hl.dsp.exec_cmd(\"playerctl play-pause\")"))

          # Mouse on the window under the pointer
          (bindOpts "mouse:272" (mkLuaInline "hl.dsp.window.drag()") { mouse = true; })
          (bindOpts "mouse:273" (mkLuaInline "hl.dsp.window.resize()") { mouse = true; })

          # Monitor brightness through DDC/CI, on the volume keys
          (bindOpts "XF86AudioRaiseVolume" (mkLuaInline "hl.dsp.exec_cmd(\"ddcutil setvcp 10 + 5\")") {
            locked = true;
            repeating = true;
          })
          (bindOpts "XF86AudioLowerVolume" (mkLuaInline "hl.dsp.exec_cmd(\"ddcutil setvcp 10 - 5\")") {
            locked = true;
            repeating = true;
          })
        ]
        ++ lib.concatMap (
          direction:
          [
            (bind direction (mkLuaInline ''hl.dsp.focus({ direction = "${direction}" })''))
            (bind "SHIFT + ${direction}" (
              mkLuaInline ''hl.dsp.window.swap({ direction = "${direction}" })''
            ))
            (bind "CTRL + ${direction}" (
              mkLuaInline ''hl.dsp.window.move({ direction = "${direction}" })''
            ))
          ]
        ) directions
        ++ map (
          index:
          bind (toString index) (mkLuaInline "hl.dsp.focus({ workspace = ${toString index} })")
        ) workspaces
        ++ map (
          index:
          bind "SHIFT + ${toString index}" (
            mkLuaInline "hl.dsp.window.move({ workspace = ${toString index} })"
          )
        ) workspaces
        ++ [
          # Audio and brightness, also while the session is locked
          (bindRawOpts "XF86AudioRaiseVolume" (ipc "volume-up") {
            locked = true;
            repeating = true;
          })
          (bindRawOpts "XF86AudioLowerVolume" (ipc "volume-down") {
            locked = true;
            repeating = true;
          })
          (bindRawOpts "XF86AudioMute" (ipc "volume-mute") {
            locked = true;
          })
        ];
    };
  };
}
