{
  flake.modules.nixos."host-ilenovo" =
    { config, lib, pkgs, ... }:
    {
      imports = [
        ../../../nixos/hosts/ilenovo-motd.nix
        ../../../nixos/hosts/ilenovo-tools.nix
      ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Laptop: do not flag "silent" when the lid is closed / offline.
      fleet.deployReport.silentAfter = null;

      fleet.deployReport.tokenFile = lib.mkIf (config.sops.secrets ? nixos-manager-report)
        config.sops.secrets.nixos-manager-report.path;

      environment.systemPackages = [
        pkgs.vim
        pkgs.wget
        pkgs.git
      ];
    };
}
