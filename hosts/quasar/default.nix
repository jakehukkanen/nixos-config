{
  pkgs,
  username,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/nvidia.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/input-locale.nix
    ../../modules/nixos/networking.nix
    ../../modules/nixos/dev.nix
  ];

  networking.hostName = "quasar";

  # Btrfs NVMe mount tuning (merged cleanly with hardware-configuration.nix)
  fileSystems."/".options = [ "noatime" ];
  fileSystems."/home".options = [ "noatime" ];
  fileSystems."/nix".options = [ "noatime" ];

  # Secondary Linux data partition
  fileSystems."/mnt/arch-data" = {
    device = "/dev/disk/by-uuid/0c4d398b-2d60-4323-a375-609115019ac1";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
      "rw"
    ];
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "Jake";
    shell = pkgs.fish;
    # Keep user systemd services (rex, ssh-agent, etc.) alive outside interactive logins
    linger = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "video"
      "audio"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEe+GO21Ea+AB/rKpAwPGgPY5C2iiV8YnLRBGlj72R4c jake@mei"
    ];
  };

  # Initial NixOS install release on this NVMe — do not bump on routine upgrades.
  system.stateVersion = "26.05";
}
