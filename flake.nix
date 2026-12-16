{
  description = "Frost NixOS System Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sysc-greet = {
      url = "github:Nomadcxx/sysc-greet";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixos-hardware,
    home-manager,
    stylix,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    # host name -> extra hardware modules. A new machine is one line here
    # plus hosts/<name>.nix.
    hosts = {
      desktop = [
        nixos-hardware.nixosModules.common-cpu-amd
        nixos-hardware.nixosModules.common-gpu-amd
      ];
      laptop = [
        nixos-hardware.nixosModules.common-pc-laptop
      ];
    };

    mkHost = hostname: extraModules:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs;};

        modules =
          [
            ./hosts/${hostname}.nix
            ./system
            inputs.sysc-greet.nixosModules.default
            stylix.nixosModules.stylix
            home-manager.nixosModules.home-manager
            {
              networking.hostName = hostname;
              system.stateVersion = "26.05";

              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = {inherit inputs;};
                users = {
                  anton = import ./home/anton.nix;
                  miraven = import ./home/miraven.nix;
                };
              };

              programs.nh = {
                enable = true;
                clean = {
                  enable = true;
                  extraArgs = "--keep-since 4d --keep 3";
                };
                flake = "/etc/Frost";
              };
            }
          ]
          ++ extraModules;
      };
  in {
    nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;

    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      name = "Frost-dev-shell";
      packages = with pkgs; [
        alejandra
        deadnix
        git
        nh
        statix
      ];
    };
  };
}
