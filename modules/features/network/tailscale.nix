{
  flake.modules.nixos."tailscale" = {
    services.tailscale.enable = true;
    services.tailscale.openFirewall = true;
  };
}
