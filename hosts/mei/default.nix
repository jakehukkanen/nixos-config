{ username, ... }: {
  imports = [
    ../../modules/darwin
  ];

  networking.hostName = "mei";

  system.primaryUser = username;

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  # Current nix-darwin stateVersion — do not bump on routine upgrades.
  system.stateVersion = 6;
}
