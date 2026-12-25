---
# README for omnifactory.omni_image.base

# omnifactory.omni_image.base

Base role applied to every image. Provider- and cloud-agnostic.

## What it does

- Sets hostname, timezone, locale
- Creates a non-root admin user (`omniimage` by default)
- Installs common packages via `ansible.builtin.package` (distro-agnostic)
- Hardens SSH (no root password login, no password auth)
- Installs the admin SSH public key from the control machine
- Optionally reads a secret from Vault (no-op if no token)

## Variables

| Variable | Default | Description |
|---|---|---|
| `base_admin_user` | `omniimage` | Admin username |
| `base_timezone` | `UTC` | System timezone |
| `base_hostname` | `omniimage` | Hostname |
| `base_vault_addr` | `http://localhost:8200` | Vault address |
| `base_vault_token` | `""` | Vault token (from env) |

## Secrets

If `base_vault_token` is set, the role reads `secret/omniimage/base` from
Vault. The value is not written to disk or logged (`no_log: true`).
