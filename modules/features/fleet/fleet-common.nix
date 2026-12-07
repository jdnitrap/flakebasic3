# Shared fleet wiring: comin, sops hooks, reports, mesh secrets pull, rebuild aliases.
{
  flake.modules.nixos."fleet-common" = {
    imports = [ ../../../nixos/common.nix ];
  };
}
