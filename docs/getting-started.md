# Getting Started

This guide walks you through a completely local, offline first build — no cloud account, no cloud credentials, no Kubernetes cluster to provision by hand.

## Prerequisites

| Tool | Purpose | Install |
|---|---|---|
| Docker + Docker Compose | Local stack (Vault, registry, builders) | https://docs.docker.com/ |
| Terraform (>= 1.6) | Infrastructure as code | https://developer.hashicorp.com/terraform/downloads |
| Packer (>= 1.10) | Image building | https://developer.hashicorp.com/packer/downloads |
| Ansible (>= 2.16) | Configuration management | https://docs.ansible.com/ |
| kubectl | Kubernetes client | https://kubernetes.io/docs/tasks/tools/ |
| kind | Local Kubernetes cluster | https://kind.sigs.k8s.io/ |

> If you don't want to install everything locally, the `docker-compose.yml` provides a builder container with Terraform, Packer, Ansible, and kubectl pre-installed.

## 1. Clone and start the local stack

```bash
git clone https://github.com/your-org/omniimage-factory.git
cd omniimage-factory

# Start Vault (on Kubernetes via kind), a local OCI registry, and the builder
docker compose up -d
```

This brings up:

- A **kind** Kubernetes cluster running locally in Docker
- **HashiCorp Vault** inside the cluster
- A local **OCI registry** for Docker images
- An **Ansible builder** container with all tooling

## 2. Initialise Vault

Vault starts sealed. Initialise it and store the unseal keys and root token somewhere safe:

```bash
./src/scripts/if-vault init
```

The script prints:

- `Root Token` — used for the first login
- `Unseal Keys` — required to unseal Vault after restart

Unseal Vault:

```bash
./src/scripts/if-vault unseal
```

Store a test secret so the rest of the pipeline has something to read:

```bash
export VAULT_ADDR=http://localhost:8200
vault login <root-token>
vault kv put secret/omniimage/example password="changeme"
```

## 3. Build your first local VM image (QEMU/Libvirt)

Packer builds the VM, Ansible provisions it inside the builder:

```bash
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04
```

What happens under the hood:

1. Packer launches a QEMU/Libvirt VM from an Ubuntu cloud image
2. Ansible connects over SSH and runs the `omnifactory.omni_image.base` role
3. The role applies baseline hardening, installs packages, and reads secrets from Vault
4. Packer compresses the result to a `qcow2` image in `build/output/`

## 4. Build a Docker image

The same Packer + Ansible pipeline builds container images:

```bash
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var os=ubuntu-24.04 \
  -var image_tag=localhost:5000/my-image:latest
```

The image is pushed to the local registry started by `docker compose`.

## 5. Iterate

Change an Ansible role under `src/ansible/collections/omnifactory/omni_image/roles/`, then re-run the Packer build. Because the local stack persists between runs, you can iterate quickly without cloud costs or network delays.

## Clean up

```bash
docker compose down
# To destroy the kind cluster and Vault data too:
docker compose down -v
```

## What's next

- [Architecture](architecture.md) — how Terraform, Packer, Ansible, Vault, and Kubernetes interact
- [Providers](providers.md) — add AWS, Azure, GCP, OpenStack, Libvirt, VMware targets
- [Vault on Kubernetes](vault-kubernetes.md) — operate Vault in production-like mode locally
