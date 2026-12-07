# Host menu — flakebasic-style. Each computer is a list of feature names.
# Console-owned overlays live under manager/hosts/<name>/ (not hand features).
{
  config,
  inputs,
  lib,
  ...
}:
let
  features = config.flake.modules.nixos;
  system = "x86_64-linux";

  hostHardware = hostName: ../hosts/${hostName}/hardware-configuration.nix;
  hostHardwareModules =
    hostName:
    let
      p = hostHardware hostName;
      check = builtins.tryEval (builtins.pathExists p);
    in
    if check.success && check.value then [ p ] else [ ../nixos/hardware-placeholder.nix ];

  managerApply = hostName: (import ../manager/apply.nix ../manager/hosts/${hostName}/managed.json);

  everyComputer = [
    features.fleet-common
    features.users
    features.state-version
    features.hm-fleet
  ];

  computer =
    hostName: extras:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules =
        everyComputer
        ++ extras
        ++ [
          inputs.comin.nixosModules.comin
          inputs.home-manager.nixosModules.home-manager
          inputs.sops-nix.nixosModules.sops
          { networking.hostName = hostName; }
          (managerApply hostName)
        ]
        ++ hostHardwareModules hostName;
    };

  mkColmenaNode =
    name: extras:
    {
      deployment = {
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
        buildOnTarget = false;
      };
      imports =
        everyComputer
        ++ extras
        ++ [
          inputs.comin.nixosModules.comin
          inputs.home-manager.nixosModules.home-manager
          inputs.sops-nix.nixosModules.sops
          { networking.hostName = name; }
          (managerApply name)
        ]
        ++ hostHardwareModules name;
    };

  hostExtras = {
    demo1 = [
      features.desktop-gnome
      features.host-demo1
    ];
    demo2 = [
      features.desktop-plasma
      features.host-demo2
    ];
    ilenovo = [
      features.desktop-gnome
      features.openssh
      features.tailscale
      features.host-ilenovo
    ];
    nixos-manager = [
      features.openssh
      features.host-nixos-manager
    ];
  };
in
{
  flake.nixosConfigurations = lib.mapAttrs (name: extras: computer name extras) hostExtras;

  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      meta = {
        nixpkgs = import inputs.nixpkgs {
          inherit system;
          overlays = [ ];
        };
        specialArgs = { inherit inputs; };
      };
    }
    // lib.mapAttrs (name: extras: mkColmenaNode name extras) hostExtras
  );
}
