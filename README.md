# flakebasic3

**One repo, every machine** — a small fleet flake shaped like the [nixos-manager video](https://youtu.be/6RzpxML3bPw) / [TheOlympusCloud/nixos-manager](https://github.com/TheOlympusCloud/nixos-manager) starter.

This tree is for **testing what the video sells**: shared flake → encrypted secrets (sops) → pull-deploy (comin) → optional web console (nixos-manager).

## Machines

| Host | Role |
|------|------|
| `demo1` | Basic **GNOME** desktop + two hostname services (motd, tools) |
| `demo2` | Basic **Plasma** desktop + two hostname services (motd, tools) |
| `nixos-manager` | Console box (`services.nixos-manager` on :8080) |

Users (all hosts): **`admin1`**, **`user1`**, **`user2`** (not John/Admin).

## Layout (video starter)

- `flake.nix` — inputs + every `hosts/<name>/` → `nixosConfigurations.<name>`
- `hosts/<name>/` — `default.nix`, `managed.json` (console edits), hostname services
- `modules/common.nix` — **comin** for everyone + secrets/report hooks
- `modules/managed.nix` — applies `managed.json` without rewriting hand Nix
- `modules/secrets.nix` — **sops-nix** wiring (nixos-manager fills `secrets/` + `.sops.yaml`)
- `home/` — home-manager for the three test users

## Try the video loop (high level)

1. Push this repo (public GitHub or Forgejo).
2. Install / switch a VM as `.#nixos-manager`, set password hash, open `:8080`.
3. Connect the git remote in the console (Settings).
4. Point `modules/common.nix` comin `url` at that remote (already set to GitHub path).
5. Bring up `demo1` / `demo2` VMs with matching hostnames; comin pulls `main`.
6. Edit in console or by hand → check → commit → push → watch Deployments.

See **`VIDEO.md`** for a chapter-style map to the YouTube talk.

## Local checks (no metal switch required)

```bash
cd /home/John/Documents/Flakes/flakebasic3
nix flake metadata
nix eval '.#nixosConfigurations' --apply 'x: builtins.attrNames x'
nix eval '.#nixosConfigurations.demo1.config.networking.hostName'
```

Hardware is a **placeholder** until you install for real (`modules/hardware-placeholder.nix`).
