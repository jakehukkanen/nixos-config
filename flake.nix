{
  description = "Jake's multi-OS NixOS & nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      rex,
      ...
    }@inputs:
    let
      username = "jake";
    in
    {
      nixosConfigurations.quasar = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs username; };
        modules = [
          ./modules/shared/nix.nix
          ./hosts/quasar
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs username; };
            home-manager.users.${username} = {
              imports = [
                ./modules/home/common.nix
                ./modules/home/ssh.nix
                ./modules/home/dotfiles.nix
                ./modules/home/linux-desktop.nix
              ];
            };
          }
        ];
      };

      darwinConfigurations.mei = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit inputs username; };
        modules = [
          ./modules/shared/nix.nix
          ./hosts/mei
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs username; };
            home-manager.users.${username} = {
              imports = [
                ./modules/home/common.nix
                ./modules/home/ssh.nix
                ./modules/home/dotfiles.nix
              ];
            };
          }
        ];
      };
    };
}
