# System wide command line tools.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [

    # Tools
    qbittorrent
    winetricks

    # Screen capture and Wayland helpers
    grim
    slurp
    wl-clipboard
    xdg-utils
    playerctl
    libnotify

    # Navidrome desktop client
    navely

    # Navely runtime libraries
    alsa-lib
    libGL
    libxkbcommon
    wayland
    vulkan-loader
    libx11
    libxcursor
    libxi
    libxrandr
    libxext

    # Navely build toolchain
    cargo
    rustc
    rustfmt
    clippy
    rust-analyzer
    pkg-config
    gcc

    # Media
    ffmpeg
    ffmpegthumbnailer
    mpv
    mpvpaper
    libwebp
    libjxl
    librsvg
    imagemagick

    # System tools
    pciutils
    usbutils
    lm_sensors
    eza
    bat
    fzf
    hwinfo
    inxi
    file
    unzip
    zip
    wget
    curl
    rsync
    ntfs3g
    exfatprogs
    ddcutil
    jq

    # Disks and encryption
    gparted
    parted

    # AI
    kiro
  ];
}
