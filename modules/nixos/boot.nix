{ pkgs, ... }: {
  # Limine bootloader with Secure Boot signing ready via sbctl.
  # autoGenerateKeys creates /var/lib/sbctl keys on first switch without requiring
  # UEFI Secure Boot to be enrolled yet. See docs/ARCHITECTURE.md to enroll keys.
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.limine = {
    enable = true;
    maxGenerations = 10;
    secureBoot = {
      enable = true;
      autoGenerateKeys = true;
      autoEnrollKeys.enable = false;
    };
  };

  environment.systemPackages = [ pkgs.sbctl ];

  # Use the default nixos-unstable kernel (tested & binary-cached with Nvidia).
  boot.kernelModules = [
    "ntsync"
    "uinput"
  ];

  boot.kernelParams = [
    "preempt=full"
    "threadirqs"
  ];

  # Periodic SSD TRIM (complements Btrfs's default discard=async and covers /boot + ext4 mounts).
  services.fstrim.enable = true;

  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "zstd";
    memoryPercent = 100;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
    "vm.page-cluster" = 0;
    "kernel.sysrq" = 1;
  };

  # Linux-specific Nix maintenance schedules
  nix.gc.dates = "weekly";
  nix.settings.auto-optimise-store = true;
}
