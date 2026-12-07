# Fleet test users (admin1 / user1 / user2) — not John/Admin from daily flakebasic.
{
  flake.modules.nixos."users" = {
    imports = [ ../../../nixos/users.nix ];
  };
}
