{
  description = "NixOS config Matth from scratch";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    serpantinum.url = "github:ilyamiro/serpantinum";
    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, serpantinum, caelestia-shell, ... }: {
    nixosConfigurations.nixos-matth = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs = { inherit serpantinum caelestia-shell; };
      modules = [
        ./configuration.nix
        serpantinum.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit serpantinum caelestia-shell; };
            users.matthieu = import ./home-manager.nix;
            users.matth = import ./home-manager.nix;
            users.matth-caelestia = import ./home-manager.nix;
            backupFileExtension = "backup";
          };
        }
      ];
    };
  };
}
