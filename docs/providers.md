# Providers (Cloud & VM)

OmniImage Factory is provider-pluggable. The same Ansible roles and Packer templates target public clouds **and** local hypervisors. You choose the target by selecting a Packer builder and a set of Terraform variables — no code changes required.

## Supported targets

| Target type | Provider | Packer builder | Output | Terraform |
|---|---|---|---|---|
| Public cloud | Amazon EC2 | `amazon-ebs` | AMI | `aws` |
| Public cloud | Microsoft Azure | `azure-rm` | Managed Image / Gallery | `azurerm` |
| Public cloud | Google Cloud | `googlecompute` | Custom Image | `google` |
| Public cloud | OpenStack | `openstack` | Image | `openstack` |
| Local VM | Libvirt / KVM | `qemu` | QCOW2 | `libvirt` |
| Local VM | VMware | `vmware-iso` | VMDK / OVA | `vsphere` |
| Local VM | QEMU (standalone) | `qemu` | QCOW2 | — |
| Container | Docker | `docker` | OCI / Docker image | — |

## Selecting a target

Each Packer template under `src/packer/builders/` declares its builder. For example, a QEMU/Libvirt build:

```hcl
# src/packer/builders/qemu.pkr.hcl
packer {
  required_plugins {
    qemu = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/qemu"
    }
  }
}

variable "os" {
  type    = string
  default = "ubuntu-24.04"
}

source "qemu" "ubuntu" {
  iso_url      = var.iso_url
  iso_checksum = var.iso_checksum
  ssh_username = "packer"
  ssh_password = "packer"
  ...
}

build {
  sources = ["source.qemu.ubuntu"]
  provisioner "ansible" {
    playbook_file = "ansible/playbooks/build-image.yml"
    ...
  }
}
```

And an Amazon AMI build:

```hcl
# src/packer/builders/amazon.pkr.hcl
packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}

source "amazon-ebs" "ubuntu" {
  ami_name      = "image-factory-${timestamp()}"
  instance_type = "t3.medium"
  region        = var.region
  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-jammy-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"] # Canonical
  }
  ...
}
```

Run either with the same entry point:

```bash
# Local VM image
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl

# Cloud AMI (requires AWS credentials in env)
./src/scripts/if-packer build src/packer/builders/amazon.pkr.hcl
```

## Terraform providers

Terraform definitions under `src/terraform/` are organised so you can import only the provider you need:

```
src/terraform/
├── providers.tf        # required_providers block (pick your providers)
├── variables.tf        # shared input variables
├── instances/
│   ├── aws/            # EC2 launch template + AMI data source
│   ├── azurerm/        # Azure VM + gallery image definition
│   ├── google/         # GCP instance + custom image
│   ├── openstack/      # OpenStack instance + image
│   ├── libvirt/        # local KVM/QEMU domain
│   └── vsphere/        # VMware VM + template
├── terragrunt.hcl      # per-environment wrapper
└── outputs.tf
```

Enable only the providers you use in `providers.tf`:

```hcl
terraform {
  required_providers {
    aws    = { source  = "hashicorp/aws"    }
    azurerm = { source = "hashicorp/azurerm" }
    google  = { source = "hashicorp/google"  }
    libvirt = { source = "dmacvicar/libvirt" }
  }
}
```

## Authentication

Credentials are **never hard-coded**. Each provider reads from its standard environment variables:

| Provider | Environment variables |
|---|---|
| AWS | `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` |
| Azure | `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID` |
| GCP | `GOOGLE_APPLICATION_CREDENTIALS` or `GCP_CREDENTIALS` |
| OpenStack | `OS_AUTH_URL`, `OS_USERNAME`, `OS_PASSWORD`, etc. |
| Libvirt | `LIBVIRT_URI` (default `qemu:///system`) |
| VMware | `VSPHERE_USER`, `VSPHERE_PASSWORD`, `VSPHERE_SERVER` |

Vault secrets (passwords, keys, tokens used inside images) come from the running Vault instance — see [Vault on Kubernetes](vault-kubernetes.md).

## Adding a new provider

1. Add the Packer builder plugin to `src/packer/plugins.pkr.hcl`.
2. Add a builder template under `src/packer/builders/<provider>.pkr.hcl`.
3. Add the Terraform provider to `src/terraform/providers.tf` and resources under `src/terraform/instances/<provider>/`.
4. Document the required environment variables above.

No changes to Ansible roles are needed — they are provider-agnostic by design.
