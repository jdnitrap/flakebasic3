# Hostname service 2 for demo2: small tools set for this host only.
{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.ripgrep
    pkgs.tree
  ];
}
