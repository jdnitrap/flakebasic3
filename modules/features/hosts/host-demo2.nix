{
  flake.modules.nixos."host-demo2" = { pkgs, ... }: {
    imports = [
      ../../../nixos/hosts/demo2-motd.nix
      ../../../nixos/hosts/demo2-tools.nix
    ];
    environment.systemPackages = [
      pkgs.vim
      pkgs.wget
    ];
  };
}
