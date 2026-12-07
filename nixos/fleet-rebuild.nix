# Short helpers so you don't type the full nixos-rebuild flake line.
# On any fleet host:
#   fleet-rebuild          → switch to github:jdnitrap/flakebasic3#<hostname>
#   fleet-rebuild boot     → boot (apply next reboot)
#   fleet-rebuild switch   → same as default
# Optional local checkout:
#   fleet-rebuild switch /path/to/flakebasic3
{ config, pkgs, lib, ... }:
let
  host = config.networking.hostName;
  defaultFlake = "github:jdnitrap/flakebasic3";
  fleet-rebuild = pkgs.writeShellApplication {
    name = "fleet-rebuild";
    text = ''
      set -euo pipefail
      action="''${1:-switch}"
      flake_root="''${2:-${defaultFlake}}"
      case "$action" in
        switch|boot|test|build|dry-build|dry-activate) ;;
        -h|--help|help)
          cat <<EOF
      Usage: fleet-rebuild [switch|boot|test|build] [flake-url-or-path]

      Default: fleet-rebuild switch
        → sudo nixos-rebuild switch --flake ${defaultFlake}#${host}

      Examples:
        fleet-rebuild
        fleet-rebuild boot
        fleet-rebuild switch /home/John/Documents/Flakes/flakebasic3
        fleet-rebuild switch .
      EOF
          exit 0
          ;;
        *)
          echo "Unknown action: $action (try: switch boot test build)" >&2
          exit 1
          ;;
      esac
      target="''${flake_root}#${host}"
      echo "→ sudo nixos-rebuild $action --flake $target" >&2
      exec sudo nixos-rebuild "$action" --flake "$target"
    '';
  };
in
{
  environment.systemPackages = [ fleet-rebuild ];
  # Handy for interactive shells (bash/zsh pick these up on NixOS).
  environment.shellAliases = {
    fr = "fleet-rebuild";
    frb = "fleet-rebuild boot";
  };
}
