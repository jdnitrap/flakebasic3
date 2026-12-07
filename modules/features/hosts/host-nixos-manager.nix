# Template console host entry (lab VM). Live console runs on zenbook via daily flakebasic.
{
  flake.modules.nixos."host-nixos-manager" =
    { inputs, config, pkgs, ... }:
    {
      imports = [ inputs.nixos-manager.nixosModules.default ];

      services.nixos-manager = {
        enable = true;
        openFirewall = true;
        author = {
          name = "flakebasic3";
          email = "flakebasic3@localhost";
        };
        passwordHashFile = "/var/lib/secrets/nixos-manager-password";
        checks.build = false;
      };

      environment.systemPackages = [
        config.services.nixos-manager.package
        pkgs.git
      ];

      # Console box only needs admin1 home from hm-fleet; user1/user2 still defined.
    };
}
