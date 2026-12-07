# home-manager users for the three fleet test accounts.
{
  flake.modules.nixos."hm-fleet" = {
    home-manager.users.admin1 = import ../../../home/admin1.nix;
    home-manager.users.user1 = import ../../../home/user1.nix;
    home-manager.users.user2 = import ../../../home/user2.nix;
  };
}
