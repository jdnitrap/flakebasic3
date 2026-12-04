{ pkgs, ... }:
{
  home.packages = [ pkgs.htop pkgs.git ];
  programs.git.enable = true;
  home.stateVersion = "26.05";
}
