# System wide command line tools.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Screen capture and Wayland helpers
    grim
    slurp
    wl-clipboard
    xdg-utils
    playerctl
    libnotify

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
