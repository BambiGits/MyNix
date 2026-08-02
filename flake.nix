{
  description = "NixOS Flake with Niri and Home Manager";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    
    # 1. FIXED TYPO: changed sobidoo to sodiboo
    niri.url = "github:sodiboo/niri-flake"; 

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, niri, home-manager, ... }@inputs: {
    # This handles your unified, full system updates
    nixosConfigurations."lil_nix" = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.lil_nix = import ./home.nix;
          home-manager.backupFileExtension = "hm-backup";
          
          # 2. FIXED: Passes your flake inputs down into home.nix properly
          home-manager.extraSpecialArgs = { inherit inputs; }; 
        }
      ];
    };
    homeConfigurations."lil_nix" = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [ ./home.nix ];
      extraSpecialArgs = { inherit inputs; }; 
    };
  };
}
