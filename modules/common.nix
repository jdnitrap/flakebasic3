# Settings shared by every machine (video: comin + secrets + reports).
{ config, lib, ... }:
{
  imports = [
    ./report-deployments.nix
    ./binary-cache.nix
    ./secrets.nix
    ./tailscale-auth.nix
    ./fleet-rebuild.nix
    ./fleet-secrets-pull.nix
  ];

  # Design B: after Tailscale join, pull named secrets from zenbook sidecar :8081.
  fleet.meshSecrets.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Each machine pulls this repository and switches to nixosConfigurations.<hostname>.
  # After you push flakebasic3 to GitHub/Forgejo, set url to that remote.
  services.comin = {
    enable = true;
    remotes = [
      {
        name = "origin";
        url = "https://github.com/jdnitrap/flakebasic3.git";
        branches.main.name = "main";
        auth.access_token_path = lib.mkIf (config.sops.secrets ? comin-token) config.sops.secrets.comin-token.path;
      }
    ];
  };

  # After Tailscale auth-key join, machines reach the console over the mesh.
  # zenbook-um3406ga Tailscale IPv4 (update if that IP changes).
  fleet.deployReport.url = "http://100.112.170.12:8080";

  fleet.binaryCache = {
    url = null;
    publicKey = null;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };
}
