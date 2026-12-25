# Welcome to OmniImage Factory

**OmniImage Factory** is a vendor-neutral, cloud-agnostic framework for building machine images — **AMIs, VM images, and Docker images** — using **Ansible, Terraform, Packer, and Ansible Galaxy**.

It bundles a self-hosted **HashiCorp Vault on Kubernetes** so you can develop, test, and validate the entire image pipeline locally, without a cloud account or any cloud credentials.

## What problem it solves

Building golden images today usually means tying yourself to one cloud:

- AMIs require AWS accounts and AMIs as source
- Azure images require Azure galleries and credentials
- VM images require a hypervisor and different provisioning logic per platform
- Secrets get scattered across cloud secret managers

OmniImage Factory removes that lock-in. The same Ansible playbooks provision a public-cloud instance **or** a local Libvirt/VMware VM. Packer produces AMIs, Azure images, GCP images, QCOW2/VMDK, and OCI Docker images from one template model. Vault on Kubernetes centralises secrets and works offline on your laptop.

## Core capabilities

| Capability | How it's built | Output |
|---|---|---|
| Public-cloud VM images | Terraform + Packer + Ansible | AMI / Azure image / GCP image / OpenStack image |
| Local VM images | Packer (qemu/libvirt/vmware-iso) + Ansible | QCOW2 / VMDK / OVA |
| Container images | Packer (docker builder) + Ansible | Docker / OCI image |
| Secrets management | Vault on Kubernetes (kind/minikube) | Encrypted, auditable secrets |
| Offline/local validation | Docker Compose + local k8s | Full pipeline without cloud |

## Tech stack

- **Terraform** — infrastructure as code for cloud and VM targets
- **Packer** — image building (AMI, VM, Docker) with community plugins
- **Ansible** — configuration management and image provisioning
- **Ansible Galaxy** — reusable role distribution (`omnifactory.omni_image`)
- **HashiCorp Vault** — secrets management, self-hosted on Kubernetes
- **Kubernetes** — local test cluster (kind / minikube) for Vault and validation
- **Docker Compose** — one-command local stack for offline development
- **MkDocs** — this documentation site

## Five-minute local start

You need **Docker** and **Docker Compose**. No cloud account, no AWS credentials, no Kubernetes cluster to manage up front.

```bash
# Clone the repository
git clone https://github.com/your-org/omniimage-factory.git
cd omniimage-factory

# Start the local stack: Vault on Kubernetes (kind) + local registry
docker compose up -d

# Initialise Vault and retrieve the root token / unseal keys
./src/scripts/if-vault init

# Build a local QEMU/Libvirt VM image with Packer + Ansible
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04

# Build a Docker image using the same pipeline
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl
```

## Who is this for

- Platform engineers building golden images across multiple clouds
- Security teams that want a self-hosted Vault instead of cloud secret managers
- Open-source maintainers publishing image-building tooling without vendor tie-in
- Anyone who wants to validate image builds locally before pushing to the cloud

## Next steps

- [Getting Started](getting-started.md) — install tools, run your first local build
- [Architecture](architecture.md) — how the pieces fit together
- [Providers](providers.md) — supported clouds and hypervisors
- [Vault on Kubernetes](vault-kubernetes.md) — self-hosted secrets, offline

---

*OmniImage Factory is intentionally free of any vendor-specific branding, container registry, or infrastructure. It is designed to be open-source friendly and portable.*
