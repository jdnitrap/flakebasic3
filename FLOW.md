# flakebasic3 — flow diagram

How this repo matches the [One Repo, Every Machine](https://youtu.be/6RzpxML3bPw) idea: one git flake describes every machine; optional console edits; machines pull and switch.

## Big picture

```mermaid
flowchart TB
  subgraph repo["Git repo: jdnitrap/flakebasic3"]
    flake["flake.nix\n(inputs + builds every hosts/* folder)"]
    hosts["hosts/\ndemo1 · demo2 · nixos-manager"]
    common["modules/common.nix\n(comin + sops hooks + HM defaults)"]
    managed["modules/managed.nix\n+ hosts/*/managed.json"]
    secrets["modules/secrets.nix\n+ secrets/ + .sops.yaml"]
    home["home/\nadmin1 · user1 · user2"]
  end

  subgraph people["You / console"]
    edit["Edit by hand\nor nixos-manager UI"]
    push["git commit + push to main"]
  end

  subgraph machines["Machines (same hostname as folder)"]
    mgr["nixos-manager\nconsole :8080"]
    d1["demo1\nGNOME + 2 host services"]
    d2["demo2\nPlasma + 2 host services"]
  end

  edit --> repo
  repo --> push
  push --> comin["comin on each machine\npulls main"]
  comin --> d1
  comin --> d2
  comin --> mgr
  flake --> hosts
  hosts --> common
  hosts --> managed
  hosts --> home
  common --> secrets
  mgr -.->|"Settings / Secrets / Deployments"| repo
```

## Build path (how a machine config is made)

```mermaid
flowchart LR
  A["hosts/NAME/default.nix"] --> D["nixosConfigurations.NAME"]
  B["hosts/NAME/managed.json"] --> M["modules/managed.nix"]
  M --> D
  C["modules/common.nix"] --> D
  H["home/*.nix via home-manager"] --> D
  U["modules/users.nix\nadmin1 user1 user2"] --> A
  S1["service-motd.nix"] --> A
  S2["service-tools.nix"] --> A
  D --> OUT["System closure\n(what comin would switch to)"]
```

## Part-by-part

### `flake.nix`
Pins inputs (`nixpkgs`, `home-manager`, `comin`, `sops-nix`, `disko`, `nixos-manager`).  
Any folder under `hosts/` with a `default.nix` becomes `nixosConfigurations.<folder>`.  
**Hostname must match the folder name** so comin deploys the right config.

### `hosts/demo1/`
Basic **GNOME** demo machine.
- `default.nix` — DE, users’ home-manager, imports
- `service-motd.nix` — hostname service 1 (banner)
- `service-tools.nix` — hostname service 2 (curl, jq)
- `managed.json` — packages/settings the console can change without rewriting Nix

### `hosts/demo2/`
Same idea with **Plasma**, different tools package set (ripgrep, tree).

### `hosts/nixos-manager/`
Runs **`services.nixos-manager`** (port 8080): fleet graph, checks, secrets UI, deployments.  
This is the product the video is selling. Needs a password hash file on the machine before login works.

### `modules/common.nix`
Shared by **every** machine:
- enables **comin** → pulls `https://github.com/jdnitrap/flakebasic3.git` `main`
- hooks for deploy reports and optional binary cache
- home-manager defaults

### `modules/managed.nix` + `managed.json`
Video pattern: UI/click edits land in JSON; this module applies them.  
Hand-written Nix in `default.nix` / service files stays readable and is not rewritten.

### `modules/secrets.nix` + `secrets/`
**sops-nix** wiring. The console (or you) fill encrypted secrets and `.sops.yaml`.  
Machines decrypt with their own keys. Do not put plaintext secrets in git.

### `modules/users.nix` + `home/`
Shared test accounts: **admin1** (wheel), **user1**, **user2**.  
Not the forked flakebasic `John` / `Admin` accounts.

### `modules/hardware-placeholder.nix`
Fake disk layout so configs **evaluate** before real hardware exists.  
Replace when you install a real VM or metal.

### `.forgejo/workflows/check.yml`
Optional CI check on push (Forgejo Actions). Fine to ignore on GitHub-only use; the console can check too.

## Typical loop (what you do)

```mermaid
sequenceDiagram
  participant You
  participant Git as GitHub flakebasic3
  participant Console as nixos-manager :8080
  participant Demo as demo1 / demo2

  You->>Git: edit hosts/ or open console
  Console->>Git: commit / push (if using UI)
  You->>Git: push main
  Demo->>Git: comin pulls main
  Demo->>Demo: switch to nixosConfigurations.hostname
  Demo->>Console: optional deploy report
  Console->>You: Deployments / Health views
```

1. Change something (hand edit or console).  
2. Check / commit / push to `main`.  
3. Each machine’s **comin** pulls and switches to `nixosConfigurations.<its hostname>`.  
4. Console shows fleet health and what deployed (once `fleet.deployReport.url` points at it).

## What this is not

- Not your live Zenbook config (that stays on flakebasic / whatever you boot today).  
- Not Synapse (that lives on flakebasic2).  
- Hardware is placeholder until you install demos for real.

## Quick commands

```bash
cd /home/John/Documents/Flakes/flakebasic3
nix eval '.#nixosConfigurations' --apply 'x: builtins.attrNames x'
# → [ "demo1" "demo2" "nixos-manager" ]
```

Repo: https://github.com/jdnitrap/flakebasic3
