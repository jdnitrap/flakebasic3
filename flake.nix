{
  description = "flakebasic3 — one repo, every machine (nixos-manager / comin / sops / colmena)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-manager = {
      url = "github:TheOlympusCloud/nixos-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Push deploys from zenbook over Tailscale (alongside comin pull).
    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, colmena, ... }@inputs:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";

      hostModules =
        name: [
          ./hosts/${name}
          (import ./modules/managed.nix ./hosts/${name}/managed.json)
          ./modules/common.nix
          inputs.comin.nixosModules.comin
          inputs.home-manager.nixosModules.home-manager
        ];

      mkHost =
        name:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = hostModules name;
        };

      hosts = builtins.attrNames (
        lib.filterAttrs (
          name: type: type == "directory" && builtins.pathExists (./hosts + "/${name}/default.nix")
        ) (builtins.readDir ./hosts)
      );

      # Colmena node: same modules as nixosConfigurations + deploy over Tailscale MagicDNS.
      mkColmenaNode =
        name:
        {
          deployment = {
            # Short MagicDNS name on the tailnet (ilenovo, etc.).
            targetHost = name;
            targetUser = "admin1";
            privilegeEscalationCommand = [
              "sudo"
              "-H"
              "--"
            ];
            tags = [
              "fleet"
              name
            ];
            # Build on zenbook, activate on the target (good for weak laptops).
            buildOnTarget = false;
          };
          imports = hostModules name;
        };
    in
    {
      nixosConfigurations = lib.genAttrs hosts mkHost;

      # Colmena 0.6+: expose colmenaHive (not legacy `colmena` alone).
      colmenaHive = colmena.lib.makeHive (
        {
          meta = {
            nixpkgs = import nixpkgs {
              inherit system;
              overlays = [ ];
            };
            specialArgs = { inherit inputs; };
          };
        }
        // lib.genAttrs hosts mkColmenaNode
      );

      packages.${system}.colmena = colmena.packages.${system}.colmena;
      apps.${system}.colmena = {
        type = "app";
        program = "${colmena.packages.${system}.colmena}/bin/colmena";
      };
    };
}
