# Colmena (push deploy) alongside comin (pull)

## Roles

| Tool | Direction | When |
|------|-----------|------|
| **comin** | Machine pulls git ~every 60s | Everyday console → push → apply |
| **Colmena** | You push from zenbook over Tailscale SSH | Immediate deploy; don’t want to wait for comin |

Do not run Colmena and a local `fr` / comin switch on the same host at the same second (lock errors).

## From zenbook

```bash
cd /home/John/Documents/Flakes/flakebasic3   # or: nix flake clone …

# One host
colmena apply --on ilenovo

# All fleet tags
colmena apply --on @fleet

# Build only (no activate)
colmena build --on ilenovo
```

Or without installing the CLI:

```bash
nix run /home/John/Documents/Flakes/flakebasic3#colmena -- apply --on ilenovo
```

Targets use MagicDNS hostnames (`ilenovo`, …). Target user is `admin1` with `sudo`.

## Needs

- Host on Tailscale (auth key / already joined)
- Tailscale SSH or normal SSH working for `admin1@host` with sudo
- This flake’s `colmenaHive` output (Colmena ≥ 0.6)
