{
  description = "NixOS + Niri + DMS + Matugen + Nushell Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    danksearch = {
      url = "github:AvengeMedia/danksearch";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-alien.url = "github:thiagokokada/nix-alien";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # DankMaterialShell: Comprehensive desktop shell
    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ryofiles = {
      url = "github:clem612/ryofiles";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    corner-table = {
      url = "github:BalrajSinghGidda/corner-table";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DMS greeter moved out of DankMaterialShell into dux-greeter
    dank-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self
    , nixpkgs
    , nvf
    , home-manager
    , dms
    , dank-greeter
    , nix-alien
    , nixos-hardware
    , danksearch
    , ...
    } @ inputs: {
      nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/nixos-btw/default.nix
          dank-greeter.nixosModules.default # Enable DMS login system

          nvf.nixosModules.default

          # Add nix-alien to system packages
          # Enables running unpatched binaries with automatic library detection
          ({ pkgs, ... }: {
            environment.systemPackages = [
              nix-alien.packages.x86_64-linux.nix-alien
            ];
          })

          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.balraj = import ./hosts/nixos-btw/home.nix;
              backupFileExtension = "backup";
            };
          }
        ];
      };
      nixosConfigurations.mac-btw = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/mac-btw/default.nix
          nixos-hardware.nixosModules.apple-macbook-pro-14-1
          dank-greeter.nixosModules.default # Enable DMS login system

          nvf.nixosModules.default

          # Add nix-alien to system packages
          # Enables running unpatched binaries with automatic library detection
          ({ pkgs, ... }: {
            environment.systemPackages = [
              nix-alien.packages.x86_64-linux.nix-alien
            ];
          })

          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.balraj = import ./hosts/mac-btw/home.nix;
              backupFileExtension = "backup";
            };
          }
        ];
      };
    };
}
