# Hostname service 2 for demo1: small tools set for this host only.
{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.curl
    pkgs.jq
  ];
}
