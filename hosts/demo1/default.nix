# demo1 — basic GNOME desktop + two hostname services (video fleet trial).
{ pkgs, ... }:
{
  imports = [
    ../../modules/hardware-placeholder.nix
    ../../modules/users.nix
    ./service-motd.nix
    ./service-tools.nix
  ];

  networking.hostName = "demo1";

  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  home-manager.users.admin1 = import ../../home/admin1.nix;
  home-manager.users.user1 = import ../../home/user1.nix;
  home-manager.users.user2 = import ../../home/user2.nix;

  environment.systemPackages = [ pkgs.vim pkgs.wget ];

  system.stateVersion = "26.05";
}
