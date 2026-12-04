# Console host — runs TheOlympusCloud/nixos-manager (what the video sells).
# Deploy on a VM/LXC/server first; point it at this git repo; demos pull via comin.
{
  inputs,
  modulesPath,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/hardware-placeholder.nix
    ../../modules/users.nix
    inputs.nixos-manager.nixosModules.default
  ];

  networking.hostName = "nixos-manager";

  # Minimal console box — no full desktop required.
  services.openssh.enable = true;

  services.nixos-manager = {
    enable = true;
    openFirewall = true; # :8080
    author = {
      name = "flakebasic3";
      email = "flakebasic3@localhost";
    };
    # Create before first start:
    #   install -d -m 700 /var/lib/secrets
    #   printf '%s\n' 'your-password' | nixos-manager hash-password \
    #     > /var/lib/secrets/nixos-manager-password
    passwordHashFile = "/var/lib/secrets/nixos-manager-password";
    # Light checks on a small box (machines build themselves via comin):
    checks.build = false;
  };

  environment.systemPackages = [
    config.services.nixos-manager.package
    pkgs.git
  ];

  home-manager.users.admin1 = import ../../home/admin1.nix;

  system.stateVersion = "26.05";
}
