# Keep stateVersion at 26.05 (first install marker), even on nixpkgs 26.11.
{
  flake.modules.nixos."state-version" = {
    system.stateVersion = "26.05";
  };
}
