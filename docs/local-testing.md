# Local Testing (offline)

You can validate the complete OmniImage Factory pipeline on a laptop with **Docker only** — no AWS/Azure/GCP account, no cloud credentials, and no external Kubernetes cluster.

## What runs locally

`docker compose up -d` starts:

| Service | Purpose | Port |
|---|---|---|
| kind | Local Kubernetes cluster | internal Docker network |
| Vault | Secrets server on kind | `localhost:8200` |
| Registry | Local OCI registry | `localhost:5000` |
| Builder | Terraform, Packer, Ansible, kubectl | — |

## Full offline flow

```bash
# 1. Start everything
docker compose up -d

# 2. Wait for kind + Vault to be ready
kubectl wait --for=condition=Ready pod -l app=vault -n vault --timeout=120s

# 3. Initialise and unseal Vault
./src/scripts/if-vault init
./src/scripts/if-vault unseal
export VAULT_ADDR=http://localhost:8200
vault login $(cat .vault/root-token)

# 4. Store a test secret
vault kv put secret/omniimage/test example="local-only"

# 5. Build a local QEMU/Libvirt VM image
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04

# 6. Build and push a Docker image to the local registry
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var image_tag=localhost:5000/image-factory:local

# 7. Run the image locally
docker run --rm localhost:5000/image-factory:local /bin/true
```

## Testing without Libvirt/KVM

If your host cannot run nested virtualisation, skip the QEMU build and validate with Docker only:

```bash
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl
```

The Ansible roles are identical, so a successful Docker build proves the provisioning logic works for VM images too.

## Running Molecule locally

Ansible role unit tests need no cloud:

```bash
cd src/ansible/collections/omnifactory/omni_image
molecule test -s base
molecule test -s harden
```

## CI locally

The GitHub Actions workflows (`.github/workflows/`) run against a kind cluster started in the job. You can reproduce that locally:

```bash
# Start kind the same way CI does
kind create cluster --name image-factory
kubectl apply -f src/kubernetes/
docker compose up -d
```

## Reset everything

```bash
docker compose down -v
kind delete cluster --name image-factory
rm -rf build/ .vault/
```

## Limitations

- QEMU/Libvirt builds require KVM/nested virtualisation on the host
- Windows image builds need a Windows base ISO and WinRM/SSH inside the VM
- Real cloud providers (AWS, Azure, GCP) require credentials — they are not part of the offline stack
