# Mapping the video onto flakebasic3

Source: [One Repo, Every Machine](https://youtu.be/6RzpxML3bPw) · [nixos-manager](https://github.com/TheOlympusCloud/nixos-manager)

| Video idea | In this repo |
|------------|----------------|
| One git flake for all machines | `flake.nix` + `hosts/demo1`, `hosts/demo2`, `hosts/nixos-manager` |
| Folder per machine | `hosts/<hostname>/` |
| Shared baseline | `modules/common.nix` (comin, sops hooks, HM defaults) |
| Click-to-edit without rewriting Nix | `managed.json` + `modules/managed.nix` |
| Secrets encrypted in git | `modules/secrets.nix` + `secrets/` / `.sops.yaml` (created by console) |
| Pull deploy | `services.comin` in `common.nix` → GitHub `jdnitrap/flakebasic3` |
| Try on one machine | comin `testing-<hostname>` branches (console “Try on”) |
| Web console | `hosts/nixos-manager` → `services.nixos-manager` |
| Fleet modules | optional under `modules/fleet/` later |

## Demo machines

Two basic boxes so you can feel the fleet without your real Zenbook/katana configs:

- **demo1** — GNOME + `service-motd` + `service-tools`
- **demo2** — Plasma + `service-motd` + `service-tools`

Same users everywhere: `admin1`, `user1`, `user2`.
