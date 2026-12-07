# flakebasic3

**One repo, every machine** — a small fleet flake shaped like the [nixos-manager video](https://youtu.be/6RzpxML3bPw) / [TheOlympusCloud/nixos-manager](https://github.com/TheOlympusCloud/nixos-manager) starter.

This tree is for **testing what the video sells**: shared flake → encrypted secrets (sops) → pull-deploy (comin) → optional web console (nixos-manager).

## Machines

| Host | Role |
|------|------|
| `ilenovo` | **Real-hardware test machine** (GNOME + SSH + Tailscale). Cut this box over to `.#ilenovo` when ready. |
| `demo1` | Disposable **GNOME** demo (VM/lab) |
| `demo2` | Disposable **Plasma** demo (VM/lab) |
| `nixos-manager` | Optional in-fleet console host. **Live console runs on zenbook-um3406ga** (dendritic `flakebasic`) and manages **this** repo. |

Users (all hosts): **`admin1`**, **`user1`**, **`user2`** (not John/Admin). Lab passwords `changeme`.

## Layout (video starter)

- `flake.nix` — inputs + every `hosts/<name>/` → `nixosConfigurations.<name>` + **`colmenaHive`**
- `hosts/<name>/` — `default.nix`, `managed.json` (console edits), hostname services
- `modules/common.nix` — **comin** for everyone + secrets/report hooks
- `modules/managed.nix` — applies `managed.json` without rewriting hand Nix
- `modules/secrets.nix` — **sops-nix** wiring (nixos-manager fills `secrets/` + `.sops.yaml`)
- `home/` — home-manager for the three test users
- **`COLMENA.md`** — push-deploy from zenbook with Colmena (alongside comin pull)
- **`DESIGN-B.md`** — after Tailscale join, pull named secrets from zenbook sidecar `:8081`

## Try the video loop (high level)

1. Push this repo (GitHub: `jdnitrap/flakebasic3`).
2. On **zenbook-um3406ga**, enable `services.nixos-manager` from dendritic **flakebasic** (feature `nixos-manager-console`), with `remote` = this repo URL and a password hash file.
3. Open the console (`:8080`), confirm it cloned/pushes this fleet.
4. Comin `url` in `modules/common.nix` already points at this GitHub remote.
5. Cut **ilenovo** over to `nixos-rebuild … #ilenovo` (replace placeholder hardware with real `hardware-configuration.nix`), then use secrets/report tokens from the console.
6. Edit in console or by hand → check → commit → push → comin on ilenovo pulls `main`.

`demo1` / `demo2` stay available for disposable trials. See **`VIDEO.md`** for a chapter-style map to the YouTube talk.

## Local checks (no metal switch required)

```bash
cd /home/John/Documents/Flakes/flakebasic3
nix flake metadata
nix eval '.#nixosConfigurations' --apply 'x: builtins.attrNames x'
nix eval '.#nixosConfigurations.ilenovo.config.networking.hostName'
nix eval '.#colmenaHive.nodes' --apply 'x: builtins.attrNames x'
# Immediate push (needs SSH as admin1): colmena apply --on ilenovo
```

Hardware is a **placeholder** until you install for real (`modules/hardware-placeholder.nix`). For ilenovo, copy a real `hardware-configuration.nix` into `hosts/ilenovo/` before a production switch.
