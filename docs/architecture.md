# Architecture

OmniImage Factory is organised into four layers. The same code path builds public-cloud images (AMI, Azure, GCP, OpenStack) and local VM images (QCOW2, VMDK, OVA), plus Docker images.

## Layer diagram

```mermaid
flowchart LR
    subgraph User["User / CI"]
        CLI[if-packer / if-terraform / if-ansible]
    end

    subgraph Orchestration["Orchestration layer"]
        TF[Terraform]
        PK[Packer]
        AG[Ansible Galaxy collection]
    end

    subgraph Targets["Build targets"]
        AWS[(Amazon EC2 -> AMI)]
        AZR[(Azure -> Image)]
        GCP[(Google Compute -> Image)]
        OSP[(OpenStack -> Image)]
        LIB[Libvirt / KVM -> QCOW2]
        VMW[VMware -> VMDK/OVA]
        DOC[Docker -> OCI image]
    end

    subgraph Secrets["Secrets layer"]
        K8s[Kubernetes (kind / minikube)]
        VAULT[HashiCorp Vault]
    end

    CLI --> TF
    CLI --> PK
    PK --> AG
    AG --> Targets
    AG -.-> VAULT
    VAULT --> K8s
```

## How a build works

1. **User/CI** invokes `if-packer build` with a Packer template and variables (`os`, `provider`, `image_tag`).
2. **Packer** selects the builder plugin for the target (Amazon, Azure, Google Compute, QEMU, Docker).
3. Packer launches a temporary instance/VM/container from a source image.
4. Packer runs the **Ansible provisioner**, which invokes the `omnifactory.omni_image` Galaxy collection.
5. The Ansible playbook:
   - Applies the `base` role (users, SSH, packages, hardening)
   - Optionally applies product roles from `workspace/`
   - Reads secrets from **Vault** via the Ansible `community.hashi_vault` lookup
6. Packer captures the resulting disk/container as the final artifact (AMI, QCOW2, Docker image).

## Cloud + VM from one playbook

The Ansible roles are written to be **target-agnostic**. They do not reference AWS-specific facts (instance IDs, AMIs, security groups). Instead they use:

- Standard package managers (`apt`, `dnf`, `apk`)
- Standard users and groups
- Standard file paths (`/etc`, `/var`, `/opt`)
- Vault lookups for secrets (address and token come from environment variables)

This means the same playbook that builds an AMI can build a Libvirt QCOW2 on your laptop.

## Vault on Kubernetes

Vault is the single source of truth for secrets used during image builds:

- Runs inside a local **kind** cluster by default (offline capable)
- Configured with a file or Consul backend (persisted to a Docker volume)
- Sealed at rest; unsealed with Shamir shares
- Authenticated by the builder container via Kubernetes service account or token
- Exposed on `localhost:8200` during local development

See [Vault on Kubernetes](vault-kubernetes.md) for deployment and operations.

## Docker images as first-class artifacts

Docker images go through the same pipeline as VM images:

- Packer's `docker` builder builds a container from a base image
- Ansible provisions the running container
- Packer commits and tags the result
- The image is pushed to any OCI-compatible registry (local registry in dev, your registry in production)

See [Docker Images](docker-images.md).

## Repository layout

```
omniimage-factory/
├── README.md
├── LICENSE
├── mkdocs.yml
├── docs/                 # documentation site
├── src/
│   ├── terraform/        # cloud + VM infrastructure definitions
│   ├── packer/           # image templates (AMI, VM, Docker)
│   ├── ansible/          # Galaxy collection + playbooks
│   ├── kubernetes/       # Vault + kind manifests
│   ├── docker/           # builder + runtime images
│   └── scripts/          # if-* CLI wrappers
├── workspace/            # your products and collections
├── docker-compose.yml    # local all-in-one stack
└── .github/workflows/    # CI (runs against local kind cluster)
```

## Design principles

1. **Cloud-agnostic** — no hard-coded AWS account IDs, regions, AMIs, or Azure resource groups.
2. **Cloud + VM** — public cloud and local hypervisors share the same Ansible roles.
3. **Vault everywhere** — secrets come from Vault, never from environment-variable sprawl or `.env` files committed to git.
4. **Offline-first** — the full pipeline validates on a laptop with Docker only.
5. **Open-source friendly** — zero vendor-specific strings, logos, or container registry references.
