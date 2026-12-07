# Credentials path: sops tailscale-authkey → join mesh → use mesh for console/comin.
#
# Flow for a new lab machine once its SSH host age key is in .sops.yaml and
# secrets/common.json is encrypted for that host:
#   1. Rebuild/comin applies this config
#   2. sops decrypts auth key with the machine SSH host key
#   3. tailscaled up with authKeyFile → joins Tailscale
#   4. comin + deploy reports use the mesh to reach git / zenbook:8080
#
# Do not assign sops.secrets.* here — that recurses with `config.sops.secrets ? …`.
{ config, lib, ... }:
{
  config = lib.mkIf (config.sops.secrets ? tailscale-authkey) {
    services.tailscale.enable = true;
    services.tailscale.openFirewall = true;
    services.tailscale.authKeyFile = config.sops.secrets.tailscale-authkey.path;
    # Join with Tailscale SSH on; accept MagicDNS on the mesh.
    services.tailscale.extraUpFlags = lib.mkDefault [
      "--ssh"
      "--accept-dns"
    ];
  };
}
