# Shared test users for the fleet (video-style one-repo testing).
# Not John/Admin from flakebasic — generic accounts only.
{ ... }:
{
  users.users.admin1 = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    description = "Fleet admin (test)";
    initialPassword = "changeme"; # LAB/TEST only — replace via sops later
  };
  users.users.user1 = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" ];
    description = "Fleet user1 (test)";
    initialPassword = "changeme";
  };
  users.users.user2 = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" ];
    description = "Fleet user2 (test)";
    initialPassword = "changeme";
  };

  # Password auth OK for local demos; tighten before real deploy.
  security.sudo.wheelNeedsPassword = true;
}
