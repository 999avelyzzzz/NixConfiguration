# System wide command line tools.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [

    # Web
    librewolf

    # Tools
    qbittorrent
    tmux

    # Screen capture and Wayland helpers
    grim
    slurp
    wl-clipboard
    xdg-utils
    playerctl
    libnotify

    # Media
    libcanberra-gtk3
    ffmpeg
    ffmpegthumbnailer
    mpv
    mpvpaper
    libwebp
    libjxl
    librsvg
    imagemagick

    # System tools
    btop
    fastfetch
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

    python3

  ];
}
