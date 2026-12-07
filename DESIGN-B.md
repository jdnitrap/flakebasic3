# Design B — secrets over the mesh

## Split

| Secret | Path |
|--------|------|
| **Tailscale auth key** | Still **Design A** (sops in git) or USB / one-shot `tailscale up`. Cannot come from the mesh before join. |
| **Everything after join** | **Design B** sidecar on zenbook → host puller over Tailscale. |

Stock nixos-manager has no machine-facing secrets API. The sidecar sits beside the console.

## Pieces

| Piece | Where |
|-------|--------|
| Sidecar | Dendritic flakebasic feature `fleet-secrets-sidecar` on zenbook (`:8081`, Tailscale firewall only) |
| Store | `/var/lib/fleet-secrets/` on zenbook |
| Puller | flakebasic3 `modules/fleet-secrets-pull.nix` → `/run/secrets/mesh/` |
| Auth | Bearer token = usually the same report token (`nixos-manager-report` / Deployments token) |

## Store layout (zenbook)

```text
/var/lib/fleet-secrets/
  tokens/ilenovo              # one line: bearer token for that host
  secrets/common/example
  secrets/hosts/ilenovo/wifi
```

```bash
# After zenbook rebuild with the sidecar feature:
sudo install -d -m 750 -o fleet-secrets -g fleet-secrets /var/lib/fleet-secrets/tokens
printf '%s\n' 'REPORT_OR_DEDICATED_TOKEN' | sudo tee /var/lib/fleet-secrets/tokens/ilenovo
sudo chown fleet-secrets:fleet-secrets /var/lib/fleet-secrets/tokens/ilenovo
sudo chmod 600 /var/lib/fleet-secrets/tokens/ilenovo

printf '%s\n' 'secret-value' | sudo tee /var/lib/fleet-secrets/secrets/common/example
sudo chown -R fleet-secrets:fleet-secrets /var/lib/fleet-secrets/secrets
sudo chmod 640 /var/lib/fleet-secrets/secrets/common/example
```

Token on the host must match (sops `nixos-manager-report` or `/var/lib/nixos-manager-report/token`).

## Host flow

1. Join Tailscale (sops auth key / USB).
2. Have a bearer token file (report token via sops is fine for lab).
3. `fleet-secrets-pull.service` (+ timer every 15m) GETs `http://100.112.170.12:8081/v1/secrets`.
4. Files appear under `/run/secrets/mesh/<name>` (mode 600).

Wire apps to those paths (or copy into place with a small unit). They are **not** automatic `config.sops.secrets` entries.

## API

- `GET /health`
- `GET /v1/secrets` — JSON `{ host, secrets: { name: value } }`
- `GET /v1/secrets/<name>` — one secret

## Not in this cut

- Forking nixos-manager / admin UI for the store
- Replacing sops Tailscale auth key
- Encrypting the sidecar store at rest (filesystem permissions + mesh ACL only)
