# OmniImage Factory

Cloud-agnostic image factory for building **AMI, VM, and Docker images** using **Ansible, Terraform, Packer, and Galaxy**. Includes a self-hosted **HashiCorp Vault on Kubernetes** that can be tested locally without any cloud account.

> ⚠️ This project is intentionally free of any vendor-specific branding or infrastructure. It is designed to be open-source friendly and portable across public clouds, private clouds, and on-premise VMs.

## What it does

| Capability | Tools | Output |
|---|---|---|
| Cloud VM images (AMI, Azure images, GCP images, OpenStack images) | Terraform + Packer + Ansible | AMI / Marketplace images |
| Local VM images (Libvirt, VMware, QEMU) | Packer + Ansible + Terraform (libvirt/vsphere) | QCOW2 / VMDK / OVA |
| Container images | Packer (docker builder) + Docker | OCI / Docker images |
| Secrets management | Vault on Kubernetes | Encrypted secrets at rest/in transit |
| Local end-to-end testing | Docker Compose + kind/minikube | No cloud credentials required |

## Quick start (local, no cloud)

```bash
# 1. Clone the repo
git clone https://github.com/your-org/omniimage-factory.git
cd omniimage-factory

# 2. Start the local stack (Vault on Kubernetes + local registry)
docker compose up -d

# 3. Initialise and unseal Vault
./src/scripts/if-vault init

# 4. Build a local VM image (QEMU/Libvirt) with Packer + Ansible
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var "os=ubuntu-24.04"

# 5. Build a Docker image
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl
```

## Repository layout

```
omniimage-factory/
├── README.md                 # this file
├── LICENSE                   # MIT
├── mkdocs.yml                # documentation site
├── docs/                     # user & operator documentation
├── src/                      # framework (terraform, packer, ansible, k8s, docker)
├── workspace/                # products & collections you build on top
├── .github/workflows/        # CI (runs against local kind cluster by default)
├── docker-compose.yml        # local all-in-one stack for offline testing
└── .gitignore
```

## Core principles

- **Cloud-agnostic**: no hard-coded AWS/Azure/GCP account IDs, regions, or AMIs. Providers are pluggable through Terraform and Packer builder selection.
- **Cloud + VM**: supports public cloud instances and local hypervisors (Libvirt/KVM, VMware, QEMU) from the same Ansible playbooks.
- **Ansible Galaxy**: reusable roles are published as a collection (`omnifactory.omni_image`) consumable via `ansible-galaxy`.
- **Packer Galaxy**: Packer templates reference community/official builder plugins via the Packer plugin registry.
- **Vault on Kubernetes**: a self-managed Vault server runs inside a local Kubernetes cluster (kind/minikube) so the whole pipeline can be validated offline.
- **Docker images first-class**: container images are built with the same Packer + Ansible pipeline used for VM images.
- **Open-source friendly**: zero Stellantis or vendor-specific strings, images, or container registry references.

## Documentation

Read the full documentation at [docs/index.md](./docs/index.md) or serve it locally:

```bash
docker compose run --rm mkdocs
# then open http://localhost:8000
```

## Contributing

See [docs/contributing.md](./docs/contributing.md). This project welcomes contributions that keep it cloud-agnostic and vendor-neutral.

## License

[MIT](./LICENSE)
