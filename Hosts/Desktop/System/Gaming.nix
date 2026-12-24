# Everything game-related: Steam/Proton (Millennium), gamemode and gamescope,
# Epic Games, controllers and the ODDOR handbrake, PengVIn and Assetto Corsa.
{ inputs, pkgs, ... }:

let
  inherit (pkgs) lib;
  system = pkgs.stdenv.hostPlatform.system;
  user = "denis";

  # GE-Proton9-27: pinned because GE-Proton11 breaks CSP on Linux/Proton
  # ("Failed to load AC cached map"). CSP needs Proton 9 to patch AC.
  proton-ge = pkgs.proton-ge-bin.overrideAttrs (_: {
    version = "GE-Proton9-27";
    src = pkgs.fetchzip {
      url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton9-27/GE-Proton9-27.tar.gz";
      hash = "sha256-70au1dx9co3X+X7xkBCDGf1BxEouuw3zN+7eDyT7i5c=";
    };
    toolName = "GE-Proton9-27";
    # Name shown in Steam's compatibility tool list.
    steamDisplayName = "GE-Proton9-27";
  });

  # --- Epic Games ---
  # The Epic runtime ships its own SDL2 and udev; link the Nix libraries into it.
  nixpkgsSdl2 = pkgs.fetchFromGitHub {
    owner = "NixOS";
    repo = "nixpkgs";
    rev = "50ab793786d9de88ee30ec4e4c24fb4236fc2674";
    hash = "sha256-/bVBlRpECLVzjV19t5KMdMFWSwKLtb5RyXdjz3LJT+g=";
  };
  sdl2 = (import nixpkgsSdl2 { inherit system; }).SDL2;

  # --- ODDOR handbrake (1021:1888) USB -> uinput bridge ---
  #
  # The kernel usbhid driver does not bind to this device, but libusb can read
  # it. One Python script reads the raw interrupt endpoint and writes a virtual
  # joystick, so Wine, Proton and Assetto Corsa see a normal joystick.
  #
  # A systemd unit is still needed: the bridge must run forever, and udev kills
  # the processes that it starts.
  pythonEnv = pkgs.python3.withPackages (ps: [ ps.pyusb ps.evdev ]);

  handbrakeBridge = pkgs.writeScriptBin "oddor-handbrake-bridge" ''
    #!${pythonEnv}/bin/python3
    """Bridge the ODDOR handbrake (1021:1888) to a virtual uinput joystick.

    Input report (5 bytes):
      byte 0     : bits 0-2 = three buttons, bits 3-7 = padding
      bytes 1-2  : axis 1, uint16 little endian, range 0-32767
      bytes 3-4  : axis 2, uint16 little endian, range 0-32767

    The loop never exits. When the device is missing or disconnects, it waits
    2 seconds and tries again.
    """

    import struct
    import time

    import usb.core
    import usb.util
    from evdev import UInput, ecodes, AbsInfo

    VENDOR_ID = 0x1021
    PRODUCT_ID = 0x1888
    EP_IN = 0x81
    READ_SIZE = 64
    RETRY_DELAY = 2


    def log(msg):
        print(msg, flush=True)


    def find_device():
        return usb.core.find(idVendor=VENDOR_ID, idProduct=PRODUCT_ID)


    def run_once():
        dev = find_device()
        if dev is None:
            return False

        try:
            if dev.is_kernel_driver_active(0):
                dev.detach_kernel_driver(0)
        except (NotImplementedError, usb.core.USBError):
            pass

        dev.set_configuration()
        usb.util.claim_interface(dev, 0)

        capabilities = {
            ecodes.EV_KEY: [ecodes.BTN_TRIGGER, ecodes.BTN_THUMB, ecodes.BTN_THUMB2],
            ecodes.EV_ABS: [
                (ecodes.ABS_X, AbsInfo(value=0, min=0, max=32767, fuzz=0, flat=0, resolution=0)),
                (ecodes.ABS_Y, AbsInfo(value=0, min=0, max=32767, fuzz=0, flat=0, resolution=0)),
            ],
        }

        ui = UInput(capabilities, name="ODDOR Handbrake (bridge)", vendor=VENDOR_ID, product=PRODUCT_ID)
        log("[handbrake-bridge] device found, virtual joystick created: " + ui.device.path)

        buttons = [ecodes.BTN_TRIGGER, ecodes.BTN_THUMB, ecodes.BTN_THUMB2]
        last_btn_state = [0, 0, 0]

        try:
            while True:
                try:
                    data = dev.read(EP_IN, READ_SIZE, timeout=2000)
                except usb.core.USBError as e:
                    if e.errno == 110:
                        # Timeout: normal when the device sends nothing new.
                        continue
                    log("[handbrake-bridge] device gone or USB error (" + str(e) + "), retry in " + str(RETRY_DELAY) + "s")
                    return True

                if len(data) < 5:
                    continue

                btn_byte, axis1, axis2 = struct.unpack_from("<BHH", bytes(data), 0)

                for i in range(3):
                    state = (btn_byte >> i) & 1
                    if state != last_btn_state[i]:
                        ui.write(ecodes.EV_KEY, buttons[i], state)
                        last_btn_state[i] = state

                ui.write(ecodes.EV_ABS, ecodes.ABS_X, axis1)
                ui.write(ecodes.EV_ABS, ecodes.ABS_Y, axis2)
                ui.syn()
        finally:
            try:
                usb.util.release_interface(dev, 0)
            except usb.core.USBError:
                pass
            ui.close()


    def main():
        log("[handbrake-bridge] started, waiting for device 1021:1888...")
        while True:
            try:
                found = run_once()
                if not found:
                    time.sleep(RETRY_DELAY)
            except Exception as e:
                log("[handbrake-bridge] unexpected error: " + str(e))
                time.sleep(RETRY_DELAY)


    if __name__ == "__main__":
        main()
  '';

  # --- PengVIn ---
  # The source and package come from the official flake (Radicle repository,
  # served by the iris.radicle.network seed). We add the Vulkan/build tools
  # that `pengvin setup` needs and declare the menu entries and icons.
  pengvinUpstream = inputs.pengvin.packages.${system}.pengvin;

  pengvin = pengvinUpstream.overrideAttrs (old: {
    # Nix fetches the flake without .git; the build script reads .snapshot for
    # the revision string.
    postPatch = (old.postPatch or "") + ''
      printf '%s' "${inputs.pengvin.rev}" > .snapshot
    '';
  });

  pengvinTools = with pkgs; [
    cmake
    patch
    unzip
    spirv-tools
    pkgsCross.mingw-msvcrt-x86_64.stdenv.cc
  ];

  pengvinVulkanLibs = with pkgs; [
    vulkan-headers
    vulkan-loader
  ];

  # Extra system libraries needed to build (and load at runtime) PengVIn native
  # mods such as custom-radio: dbus, PipeWire and libcurl.
  pengvinModLibs = with pkgs; [
    dbus
    curl
    pipewire
  ];

  pengvinPkgConfigPath = lib.concatMapStringsSep ":" (
    dir: lib.makeSearchPathOutput "dev" dir pengvinVulkanLibs
  ) [
    "lib/pkgconfig"
    "share/pkgconfig"
  ];

  pengvinModPkgConfigPath = lib.concatMapStringsSep ":" (
    dir: lib.makeSearchPathOutput "dev" dir pengvinModLibs
  ) [
    "lib/pkgconfig"
    "share/pkgconfig"
  ];

  pengvinModIncludePath = lib.makeSearchPathOutput "dev" "include" pengvinModLibs;
  pengvinModLibraryPath = lib.makeLibraryPath pengvinModLibs;
  pengvinVulkanLibraryPath = lib.makeLibraryPath pengvinVulkanLibs;
  pengvinVulkanIncludePath = lib.makeSearchPathOutput "dev" "include" pengvinVulkanLibs;

  # Wrapper with the toolchain and Vulkan paths `pengvin setup` expects.
  pengvin-run = pkgs.writeShellScriptBin "pengvin" ''
    export PATH="$PATH:${lib.makeBinPath pengvinTools}"
    export PKG_CONFIG_PATH="${pengvinPkgConfigPath}:${pengvinModPkgConfigPath}''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
    export CPATH="${pengvinVulkanIncludePath}:${pengvinModIncludePath}''${CPATH:+:$CPATH}"
    export LIBRARY_PATH="${pengvinVulkanLibraryPath}:${pengvinModLibraryPath}''${LIBRARY_PATH:+:$LIBRARY_PATH}"
    export LD_LIBRARY_PATH="${pengvinVulkanLibraryPath}:${pengvinModLibraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export CMAKE_PREFIX_PATH="${pkgs.vulkan-headers}:${pkgs.vulkan-loader}''${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
    export LDFLAGS="-Wl,-rpath,${pengvinVulkanLibraryPath}:${pengvinModLibraryPath}''${LDFLAGS:+ $LDFLAGS}"
    exec ${pengvin}/bin/pengvin "$@"
  '';

  pengvinAssets = "${inputs.pengvin}/crates/pengvin-gui/assets";

  # --- Assetto Corsa Content Manager URL handler ---
  # acmanager / acstuff / nohesi links open the game through Steam.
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
  imports = [
    inputs.cachyos.nixosModules.epic-eac
  ];

  # --------------------------------------------------------------------------
  # Steam, Proton, Millennium, gamemode and gamescope
  # --------------------------------------------------------------------------
  programs.gamemode.enable = true;

  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    protontricks.enable = true;
    # Steam with Millennium theming. Millennium keeps its config and themes in
    # ~/.config/millennium and ~/.local/share/Steam/millennium.
    package = pkgs.steamWithMillennium;
    # "GE-Proton" (nixpkgs, updates with nixpkgs) and pinned "GE-Proton9-27".
    extraCompatPackages = [ proton-ge pkgs.proton-ge-bin ];
  };

  # udev rules and kernel support for gamepads and VR headsets.
  hardware.steam-hardware.enable = true;

  # Steam link and Remote Play.
  networking.firewall = {
    allowedTCPPorts = [ 27036 27037 ];
    allowedUDPPorts = [ 27031 27032 27036 ];
  };

  # Proton and native games need a high memory-map count.
  boot.kernel.sysctl."vm.max_map_count" = 2147483642;

  # --------------------------------------------------------------------------
  # Epic Games
  # --------------------------------------------------------------------------
  services.epic-eac.enable = true;

  system.activationScripts.epicProtonFix = {
    deps = [ ];
    text = ''
      for d in /home/${user}/.local/share/com.epicgames.eglv2/compat/runtime/GE-Proton*/files/lib/x86_64-linux-gnu; do
        [ -d "$d" ] || continue
        ln -sf ${sdl2}/lib/libSDL2-2.0.so.0 "$d/libSDL2-2.0.so.0"
        ln -sf ${pkgs.udev}/lib/libudev.so.1 "$d/libudev.so.1"
      done
    '';
  };

  # --------------------------------------------------------------------------
  # Controllers, steering wheel and ODDOR handbrake
  # --------------------------------------------------------------------------
  boot.kernelModules = [ "hid-playstation" ];

  hardware.uinput.enable = true;

  # Force the hiddev node for this device, so libusb can take it.
  boot.kernelParams = [ "usbhid.quirks=0x1021:0x1888:0x8" ];

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="1021", ATTR{idProduct}=="1888", MODE="0660", TAG+="uaccess"
  '';

  systemd.services.oddor-handbrake = {
    description = "ODDOR Handbrake USB to uinput bridge (1021:1888)";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    serviceConfig = {
      ExecStart = "${handbrakeBridge}/bin/oddor-handbrake-bridge";
      Restart = "always";
      RestartSec = 2;
      Nice = -5;
    };
  };

  # --------------------------------------------------------------------------
  # System packages: launchers and gaming tools
  # --------------------------------------------------------------------------
  environment.systemPackages = with pkgs; [
    epic-games-launcher
    mangohud
    pengvin-run
  ];

  # --------------------------------------------------------------------------
  # Home Manager: gaming apps, URL handlers and PengVIn entries
  # --------------------------------------------------------------------------
  home-manager.users.denis = { ... }: {
    home.packages = [
      cmUrlHandler
      pkgs.supertuxkart
      # Used by the No Hesi Linux setup helper.
      pkgs.winetricks
      pkgs.pkgsCross.mingw-msvcrt-x86_64.stdenv.cc
    ];

    # Steam: extra Proton builds from the user folder.
    home.sessionVariables.STEAM_EXTRA_COMPAT_TOOLS_PATHS = "$HOME/.steam/root/compatibilitytools.d";

    # PengVIn menu entries and icons.
    home.file = {
      ".local/share/applications/pengvin.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=PengVIn Launcher
        Comment=Set up and run the title
        Exec=${pengvin-run}/bin/pengvin gui
        Icon=pengvin
        Categories=Game;
        StartupWMClass=pengvin
        Terminal=false
      '';

      ".local/share/icons/hicolor/256x256/apps/pengvin.png".source = "${pengvinAssets}/icon-256.png";
      ".local/share/icons/hicolor/512x512/apps/pengvin.png".source = "${pengvinAssets}/icon-512.png";
      ".local/share/icons/hicolor/256x256/apps/pengvin-title.png".source = "${pengvinAssets}/title-256.png";
      ".local/share/icons/hicolor/512x512/apps/pengvin-title.png".source = "${pengvinAssets}/title-512.png";
    };

    # Assetto Corsa: acmanager://, acstuff:// and nohesi:// links.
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
  };
}
