{
  description = "Jake's multi-OS NixOS & nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # `quasar` and `nixos-eac` track NixOS 26.11 (what eac-nix targets); `mei` stays on unstable.
    nixpkgs-quasar.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager-quasar = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-quasar";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";

    # Separate CachyOS-signed boot path for Easy Anti-Cheat v2 (see docs/ARCHITECTURE.md).
    eac-nix = {
      url = "github:jakehukkanen/eac-nix";
      inputs.nixpkgs.follows = "nixpkgs-quasar";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixpkgs-quasar,
      home-manager-quasar,
      nix-darwin,
      rex,
      ...
    }@inputs:
    let
      username = "jake";

      # Shared by `quasar` and `nixos-eac` so both use identical host modules and locked inputs.
      quasarModules = [
        ./modules/shared/nix.nix
        ./hosts/quasar
        home-manager-quasar.nixosModules.home-manager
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

      mkQuasar =
        extraModules:
        nixpkgs-quasar.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs username; };
          modules = quasarModules ++ extraModules;
        };
    in
    {
      nixosConfigurations.quasar = mkQuasar [
        # Updater intentionally NOT enabled yet: EAC boot entry is deployed manually.
        # To enable later: add `inputs.eac-nix.nixosModules.update` and set
        # programs.eac-nix.update = { enable = true; flake = self.outPath; configuration = "nixos-eac"; };
      ];

      # Same host, booted via the CachyOS-signed kernel + loader for EAC games.
      # Never `nixos-rebuild switch` this output; deploy with eac-nix-esp (see docs/ARCHITECTURE.md).
      nixosConfigurations.nixos-eac = mkQuasar [
        inputs.eac-nix.nixosModules.default
        (
          { lib, ... }:
          {
            programs.eac-nix.enable = true;
            programs.eac-nix.nvidia.enable = true;
            nixpkgs.config.nvidia.acceptLicense = true; # allowUnfree + 32-bit GL come from shared modules
            # eac-nix manages its own boot entry; Limine only belongs to the ordinary output.
            boot.loader.limine.enable = lib.mkForce false;
          }
        )
      ];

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
