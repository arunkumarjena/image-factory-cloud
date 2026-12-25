# Vault on Kubernetes

OmniImage Factory includes a self-managed **HashiCorp Vault** running on Kubernetes. It is the single source of truth for secrets consumed during image builds (package repo credentials, SSH keys, join tokens, etc.). Because Vault runs in a local **kind** cluster by default, the entire pipeline can be validated offline with no cloud account.

## Architecture

```mermaid
flowchart LR
    subgraph Local["Developer laptop (Docker)"]
        COMPOSE[docker compose]
        KIND[kind cluster in Docker]
    end

    subgraph K8s["Kubernetes namespace: vault"]
        DEPLOY[Vault deployment]
        STS[Vault StatefulSet (HA)]
        SVC[Service localhost:8200]
        PVC[(Persistent volume / file backend)]
    end

    subgraph Builder["Builder container"]
        ANSIBLE[Ansible playbook]
        LOOKUP[community.hashi_vault lookup]
    end

    COMPOSE --> KIND
    KIND --> DEPLOY
    DEPLOY --> SVC
    SVC --> ANSIBLE
    ANSIBLE --> LOOKUP
    LOOKUP --> SVC
    DEPLOY --> PVC
```

## Local deployment (offline)

`docker compose` starts Vault inside a kind cluster automatically:

```bash
docker compose up -d
```

Check the Vault pod:

```bash
kubectl get pods -n vault
kubectl get svc -n vault
```

Vault is exposed on `http://localhost:8200` and starts **sealed**.

## Initialise and unseal

```bash
# Initialise Vault (generates root token + unseal shares)
./src/scripts/if-vault init

# Unseal Vault using the shares printed above
./src/scripts/if-vault unseal

# Login
export VAULT_ADDR=http://localhost:8200
vault login <root-token>
```

> Store the root token and unseal keys in your password manager. They are printed only once at initialisation time.

## Write and read secrets

```bash
# A secret consumed by Ansible during image builds
vault kv put secret/omniimage/base \
  ssh_private_key="@~/.ssh/id_ed25519" \
  package_repo_token="glpat-..."

# Read it back
vault kv get secret/omniimage/base
```

## Consuming secrets from Ansible

The `omnifactory.omni_image` collection uses the `community.hashi_vault` lookup so playbooks never embed secrets:

```yaml
- name: Fetch package token from Vault
  ansible.builtin.set_fact:
    package_token: "{{ lookup('community.hashi_vault.kv2', 'secret/omniimage/base',
                          url=env.VAULT_ADDR, token=env.VAULT_TOKEN) }}"
```

Vault address and token are provided to the builder container via environment variables (`VAULT_ADDR`, `VAULT_TOKEN`). They are **never** written to disk or committed to git.

## Production-like operation

For a production deployment you can run Vault outside kind (on any Kubernetes cluster) and point the builder at it:

```bash
export VAULT_ADDR=https://vault.example.com:8200
export VAULT_TOKEN=hvs.....
```

The same Ansible lookups work unchanged — only the address/token change.

## Backend options

| Backend | Use case | Local support |
|---|---|---|
| `file` | Single-node dev, simple persistence | ✅ kind + Docker volume |
| `consul` | HA Vault, production | ✅ via Consul on k8s |
| `raft` | Integrated storage (Vault 1.4+) | ✅ StatefulSet mode |

Switch backends in `src/kubernetes/vault/` without changing any Ansible or Packer code.

## Security notes

- Vault data is stored in a Docker volume managed by `docker compose`. Do not commit it.
- The root token and unseal keys must be treated as credentials — never add them to git.
- In production, enable TLS, authenticate via Kubernetes service accounts or OIDC, and rotate the root token after initial setup.
