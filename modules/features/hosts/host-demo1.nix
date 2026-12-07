{
  flake.modules.nixos."host-demo1" = { pkgs, ... }: {
    imports = [
      ../../../nixos/hosts/demo1-motd.nix
      ../../../nixos/hosts/demo1-tools.nix
    ];
    environment.systemPackages = [
      pkgs.vim
      pkgs.wget
    ];
  };
}
