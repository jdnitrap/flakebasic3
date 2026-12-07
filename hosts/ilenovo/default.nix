# ilenovo — real-hardware test machine for the video fleet path.
# Managed from nixos-manager on zenbook-um3406ga; pulls via comin.
{ config, lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/users.nix
    ./service-motd.nix
    ./service-tools.nix
  ];

  networking.hostName = "ilenovo";

  # EFI /boot from hardware-configuration.nix
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Reachable for remote work and report/deploy loops.
  services.openssh.enable = true;
  services.tailscale.enable = true;
  services.tailscale.openFirewall = true;

  # Laptop: do not flag "silent" when the lid is closed / offline.
  fleet.deployReport.silentAfter = null;

  # Prefer sops report token when present (set in console Secrets / Deployments).
  fleet.deployReport.tokenFile = lib.mkIf (config.sops.secrets ? nixos-manager-report)
    config.sops.secrets.nixos-manager-report.path;

  home-manager.users.admin1 = import ../../home/admin1.nix;
  home-manager.users.user1 = import ../../home/user1.nix;
  home-manager.users.user2 = import ../../home/user2.nix;

  environment.systemPackages = [
    pkgs.vim
    pkgs.wget
    pkgs.git
  ];

  system.stateVersion = "26.05";
}
