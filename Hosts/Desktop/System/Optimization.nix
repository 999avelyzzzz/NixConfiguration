# Performance and lifetime tuning: zram, kernel sysctls, TRIM, garbage collection.
{ pkgs, ... }:

{
  # Compressed swap in RAM. Keeps the disk quiet and the system fast.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  boot.kernelModules = [ "zram" "tcp_bbr" "sch_cake" ];

  boot.kernel.sysctl = {
    # zram works best with a high swap tendency and no read-ahead clustering.
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;

    # Steam and Proton games.
    "vm.max_map_count" = 2147483642;
    "vm.vfs_cache_pressure" = 50;
    "vm.dirty_background_bytes" = 67108864;
    "vm.dirty_bytes" = 268435456;

    # File watchers for editors and dev tools.
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 1024;
    "fs.file-max" = 2097152;

    # Low latency network queue and BBR congestion control.
    "net.core.default_qdisc" = "cake";
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.rmem_max" = 33554432;
    "net.core.wmem_max" = 33554432;
    "net.ipv4.tcp_fastopen" = 3;

    # Small desktop tweaks.
    "kernel.nmi_watchdog" = 0;
    "kernel.sysrq" = 1;
  };

  # SSD trim and interrupt balancing.
  services.fstrim.enable = true;
  services.irqbalance.enable = true;

  # Intel CPU thermal daemon and power management.
  services.thermald.enable = true;
  powerManagement.enable = true;
  services.upower.enable = true;

  # Automatic store optimisation and garbage collection.
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Hardening that costs nothing.
  boot.kernel.sysctl."kernel.yama.ptrace_scope" = 1;

  environment.systemPackages = with pkgs; [ btop fastfetch ];
}
