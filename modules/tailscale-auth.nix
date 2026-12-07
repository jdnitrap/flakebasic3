# When sops provides tailscale-authkey (secrets/common.json), auto-join the mesh.
# Encrypted in git; decrypted on the machine with its SSH host key (see .sops.yaml).
# Do not assign sops.secrets.* here — that recurses with `config.sops.secrets ? …`.
{ config, lib, ... }:
{
  config = lib.mkIf (config.sops.secrets ? tailscale-authkey) {
    services.tailscale.enable = true;
    services.tailscale.authKeyFile = config.sops.secrets.tailscale-authkey.path;
    # Prefer Tailscale SSH for fleet admin from zenbook.
    services.tailscale.extraUpFlags = lib.mkDefault [ "--ssh" ];
  };
}
