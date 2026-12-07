# Identifiable MOTD for the ilenovo test host.
{ ... }:
{
  environment.etc."motd".text = ''
    === flakebasic3 / ilenovo ===
    Real-hardware test machine for nixos-manager + comin.
    Console base: zenbook-um3406ga. Users: admin1, user1, user2 (lab).
  '';
}
