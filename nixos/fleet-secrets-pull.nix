# Design B client: after Tailscale is up, pull named secrets from the zenbook sidecar.
#
# Auth uses the same bearer as deploy reports when possible (sops nixos-manager-report
# or /var/lib/nixos-manager-report/token). Tailscale auth key stays Design A / USB.
{ config, pkgs, lib, ... }:
let
  cfg = config.fleet.meshSecrets;
  pull = pkgs.writeShellApplication {
    name = "fleet-secrets-pull";
    runtimeInputs = [
      pkgs.curl
      pkgs.jq
      pkgs.coreutils
    ];
    text = ''
      set -euo pipefail
      url="${cfg.url}"
      token_file="${cfg.tokenFile}"
      out_dir="${cfg.destDir}"
      mkdir -p "$out_dir"
      chmod 700 "$out_dir"

      if [[ ! -f "$token_file" ]]; then
        echo "fleet-secrets-pull: token file missing: $token_file" >&2
        exit 0
      fi
      token="$(tr -d ' \n\r\t' < "$token_file")"
      if [[ -z "$token" ]]; then
        echo "fleet-secrets-pull: empty token" >&2
        exit 0
      fi

      tmp="$(mktemp)"
      trap 'rm -f "$tmp"' EXIT
      code="$(curl -sS -o "$tmp" -w '%{http_code}' \
        -H "Authorization: Bearer $token" \
        --connect-timeout 10 \
        --max-time 60 \
        "$url/v1/secrets" || true)"
      if [[ "$code" != "200" ]]; then
        echo "fleet-secrets-pull: HTTP $code from $url/v1/secrets" >&2
        exit 1
      fi

      # Write each secret as a file named after the key (mode 600).
      mapfile -t names < <(jq -r '.secrets | keys[]' "$tmp")
      for name in "''${names[@]}"; do
        case "$name" in
          ""|*/*|.*)
            echo "fleet-secrets-pull: skip bad name: $name" >&2
            continue
            ;;
        esac
        jq -r --arg n "$name" '.secrets[$n]' "$tmp" > "$out_dir/$name"
        chmod 600 "$out_dir/$name"
      done
      echo "fleet-secrets-pull: wrote ''${#names[@]} secret(s) to $out_dir" >&2
    '';
  };
in
{
  options.fleet.meshSecrets = {
    enable = lib.mkEnableOption "pull secrets from zenbook Design B sidecar over Tailscale";
    url = lib.mkOption {
      type = lib.types.str;
      default = "http://100.112.170.12:8081";
      description = "Sidecar base URL on the mesh (no trailing slash).";
    };
    tokenFile = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/nixos-manager-report/token";
      description = "Bearer token file. Point at the sops report token path when present.";
    };
    destDir = lib.mkOption {
      type = lib.types.path;
      default = "/run/secrets/mesh";
      description = "Where pulled secrets are written (tmpfs-friendly under /run).";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pull ];

    # Prefer the sops report token when the host has it.
    fleet.meshSecrets.tokenFile = lib.mkIf (config.sops.secrets ? nixos-manager-report) (
      lib.mkDefault config.sops.secrets.nixos-manager-report.path
    );

    systemd.services.fleet-secrets-pull = {
      description = "Pull Design B secrets from zenbook sidecar";
      after = [
        "network-online.target"
        "tailscaled.service"
        "tailscaled-autoconnect.service"
      ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = lib.getExe pull;
        RemainAfterExit = true;
      };
    };

    systemd.timers.fleet-secrets-pull = {
      description = "Refresh Design B secrets from zenbook sidecar";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2m";
        OnUnitActiveSec = "15m";
        Persistent = true;
      };
    };
  };
}
