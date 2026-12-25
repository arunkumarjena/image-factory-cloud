# Packer

Packer builds the actual images — **AMIs, Azure images, GCP images, OpenStack images, QCOW2/VMDK VM images, and Docker images** — using the same Ansible playbooks for provisioning.

## Layout

```
src/packer/
├── plugins.pkr.hcl         # required Packer builder plugins
├── variables.pkr.hcl       # shared input variables
├── build.pkr.hcl           # common build block / overrides
├── ami.pkr.hcl             # Amazon AMI example
├── image_ubuntu.pkr.hcl    # Ubuntu image template
├── image_debian.pkr.hcl    # Debian image template
├── image_windows.pkr.hcl   # Windows image template (cloud-agnostic)
├── image_qnx.pkr.hcl       # QNX RTOS example
├── builders/
│   ├── amazon.pkr.hcl      # AWS amazon-ebs
│   ├── azure.pkr.hcl       # Azure azure-rm
│   ├── googlecompute.pkr.hcl # GCP googlecompute
│   ├── openstack.pkr.hcl   # OpenStack
│   ├── qemu.pkr.hcl        # QEMU / Libvirt QCOW2
│   ├── vmware-iso.pkr.hcl  # VMware VMDK/OVA
│   └── docker.pkr.hcl      # Docker / OCI image
└── ...                     # per-OS templates
```

## Select a builder

Run any template with the same CLI:

```bash
# Local VM (QCOW2) - no cloud needed
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04

# Amazon AMI (requires AWS creds)
./src/scripts/if-packer build src/packer/builders/amazon.pkr.hcl \
  -var region=us-east-1

# Docker image
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var image_tag=localhost:5000/my-app:latest
```

## Packer plugins

Plugins are declared in `plugins.pkr.hcl` and resolved from the Packer plugin registry (Packer Galaxy equivalent). Enable only the builders you use:

```hcl
packer {
  required_plugins {
    amazon   = { version = ">= 1.3.0"  source = "github.com/hashicorp/amazon" }
    azurerm  = { version = ">= 1.0.0"  source = "github.com/hashicorp/azurerm" }
    google   = { version = ">= 1.0.0"  source = "github.com/hashicorp/google" }
    qemu     = { version = ">= 1.0.0"  source = "github.com/hashicorp/qemu" }
    docker   = { version = ">= 1.0.0"  source = "github.com/hashicorp/docker" }
    vmware   = { version = ">= 1.0.0"  source = "github.com/hashicorp/vmware" }
  }
}
```

Run `packer init` to install them:

```bash
cd src/packer
packer init plugins.pkr.hcl
```

## Variables

| Variable | Description | Default |
|---|---|---|
| `os` | Operating system | `ubuntu-24.04` |
| `builder` | Packer builder name | `qemu` |
| `image_tag` | Docker/OCI image tag | `localhost:5000/image:latest` |
| `region` | Cloud region | `us-east-1` |
| `vault_addr` | Vault address | `http://localhost:8200` |
| `vault_token` | Vault token | from `VAULT_TOKEN` env |

Variables are passed via `-var` on the CLI or a `.pkrvars.hcl` file — never committed with real secrets.

## Ansible provisioner

Every template calls Ansible to provision the running instance/container:

```hcl
provisioner "ansible" {
  playbook_file = "../ansible/playbooks/build-image.yml"
  extra_vars = {
    vault_addr = var.vault_addr
    admin_user = var.admin_user
  }
}
```

## Output artifacts

| Builder | Artifact | Location |
|---|---|---|
| amazon-ebs | AMI | AWS account |
| azure-rm | Managed image | Azure gallery |
| googlecompute | Custom image | GCP project |
| qemu | QCOW2 | `build/output/` |
| vmware-iso | VMDK / OVA | `build/output/` |
| docker | OCI image | target registry |

## Build locally offline

QEMU/Libvirt and Docker builders need no cloud:

```bash
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl
```

See [local-testing.md](local-testing.md) for a full offline validation flow.
