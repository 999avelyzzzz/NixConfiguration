{
  fileSystems."/mnt/Raid" = {
    device = "/dev/disk/by-uuid/0add5546-4516-49b9-b984-451fcd6224a9";
    fsType = "btrfs";
    options = [
      "compress=zstd"
      "noatime"
    ];
  };
}
