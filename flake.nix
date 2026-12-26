{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Update T3 independently with nix flake update t3code-nixpkgs.
    t3code-nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Use upstream's package set for its required Electron version.
    xum.url = "github:coder/xum/main";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # https://github.com/nix-community/nix-index-database
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, home-manager, nix-index-database, xum, t3code-nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      lib = nixpkgs.lib;

      xumPackage = xum.packages.${system}.default;
      xumPkgs = xum.inputs.nixpkgs.legacyPackages.${system};
      # The desktop wrapper still loads Electron in Node mode. Run the server
      # CLI with standalone Node from Xum's pin instead of the older system Node.
      xumHeadless = pkgs.writeShellApplication {
        name = "xum-headless";
        runtimeInputs = [ xumPkgs.git xumPkgs.bash ];
        text = ''
          exec ${xumPkgs.nodejs_24}/bin/node ${xumPackage}/lib/xum/dist/cli/index.js \
            server --host 0.0.0.0 --port 6500 --print-auth-token "$@"
        '';
      };
      appsOverlay = _final: _prev: {
        t3code = t3code-nixpkgs.legacyPackages.${system}.t3code;
        xum = xumPackage;
        xum-headless = xumHeadless;
      };
    in
    {
      packages.${system}.xum-headless = xumHeadless;

      nixosConfigurations = {
        # System76 laptop
        system76 = lib.nixosSystem {
          inherit system;
          modules = [
            ./hardware/hardware-configuration.sys76.nix
            ./nixos/configuration.nix
            nix-index-database.nixosModules.nix-index
            home-manager.nixosModules.home-manager
            {
              system.autoUpgrade.flake = "path:/home/steven/nixos-config#system76";
              nixpkgs.overlays = [ appsOverlay ];
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.steven = import ./home/steven.nix;
            }
          ];
        };
        # Terra desktop
        desktop-amd64 = lib.nixosSystem
          {
            inherit system;
            modules = [
              ./hardware/hardware-configuration.terra.nix
              ./nixos/configuration.nix
              ./nixos/amd.pkgs.nix
              ./nixos/xum-headless.nix
              ./nixos/t3code-headless.nix
              nix-index-database.nixosModules.nix-index
              home-manager.nixosModules.home-manager
              {
                system.autoUpgrade.flake = "path:/home/steven/nixos-config#desktop-amd64";
                # Preserve Xum's absolute workspace paths on Terra. Skip until migrated.
                systemd.mounts = [ {
                  what = "/data/xum";
                  where = "/home/steven/.xum";
                  type = "none";
                  options = "bind";
                  requires = [ "data.mount" ];
                  after = [ "data.mount" ];
                  before = [ "local-fs.target" ];
                  wantedBy = [ "local-fs.target" ];
                  unitConfig.ConditionPathExists = "/data/xum/config.json";
                } ];
                nixpkgs.overlays = [ appsOverlay ];
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.users.steven = import ./home/steven.nix;
              }
            ];
          };
      };
    };
}
