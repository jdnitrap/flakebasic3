# Settings shared by every machine (video: comin + secrets + reports).
{ config, lib, ... }:
{
  imports = [
    ./report-deployments.nix
    ./binary-cache.nix
    ./secrets.nix
    ./tailscale-auth.nix
  ];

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

  # Address machines use to reach the nixos-manager console on zenbook-um3406ga.
  # Set after the console is up, e.g. "http://100.112.170.12:8080" (Tailscale).
  fleet.deployReport.url = null;

  fleet.binaryCache = {
    url = null;
    publicKey = null;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };
}
