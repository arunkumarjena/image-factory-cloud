# Vault on Kubernetes - manifests

This directory contains Kubernetes manifests for a self-managed HashiCorp Vault.

## Layout

```
src/kubernetes/vault/
├── namespace.yaml   # vault namespace
├── rbac.yaml        # service account + role + role binding
├── configmap.yaml   # vault.hcl configuration
├── deployment.yaml  # Vault deployment (file backend)
├── service.yaml     # ClusterIP service on port 8200
└── README.md        # this file
```

## Deploy locally (kind)

```bash
# kind cluster must exist (docker compose starts one)
kubectl apply -f src/kubernetes/vault/
kubectl wait --for=condition=Ready pod -l app=vault -n vault --timeout=120s

# Port-forward to reach Vault from the host
kubectl port-forward -n vault svc/vault 8200:8200

# Initialise and unseal
export VAULT_ADDR=http://localhost:8200
./src/scripts/if-vault init
./src/scripts/if-vault unseal
```

## Backend

The default Deployment uses the `file` backend (`emptyDir`), which is fine for
single-node local development. For HA/production, switch to `raft` (integrated
storage) or `consul` by editing `configmap.yaml` and scaling the deployment.

## Security

- Vault starts sealed. Initialise with `if-vault init` and unseal with
  `if-vault unseal`. Store the root token and unseal keys safely.
- Never commit `.vault/`, root tokens, or unseal keys to git.
- For production, enable TLS and authenticate via Kubernetes service accounts
  or OIDC instead of the root token.
