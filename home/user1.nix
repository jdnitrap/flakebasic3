{ pkgs, ... }:
{
  home.packages = [ pkgs.htop ];
  home.stateVersion = "26.05";
}
