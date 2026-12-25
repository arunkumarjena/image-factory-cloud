# Terraform

Terraform provisions the **build targets** — the temporary instances/VMs Packer uses to create images, and (optionally) the infrastructure that consumes the published images. All Terraform code under `src/terraform/` is cloud-agnostic: you enable only the providers you need.

## Layout

```
src/terraform/
├── providers.tf        # required_providers (enable what you use)
├── variables.tf        # shared input variables
├── terragrunt.hcl      # per-environment wrapper (optional)
├── outputs.tf
├── instances/
│   ├── aws/            # EC2 + AMI data source
│   ├── azurerm/        # Azure VM + gallery image
│   ├── google/         # GCP instance + custom image
│   ├── openstack/      # OpenStack instance
│   ├── libvirt/        # local KVM/QEMU domain
│   └── vsphere/        # VMware VM + template
└── backend.tf.example  # copy and configure your backend
```

## Select providers

Edit `src/terraform/providers.tf` to enable only your targets:

```hcl
terraform {
  required_version = ">= 1.6"

  required_providers {
    aws    = { source  = "hashicorp/aws"    }
    azurerm = { source = "hashicorp/azurerm" }
    google  = { source = "hashicorp/google"  }
    libvirt = { source = "dmacvicar/libvirt" }
    vsphere = { source = "hashicorp/vsphere" }
  }
}
```

No provider is enabled by default — this keeps the project free of any vendor assumption.

## Example: local Libvirt VM (offline, no cloud)

```hcl
# src/terraform/instances/libvirt/main.tf
resource "libvirt_domain" "build_vm" {
  name   = "image-factory-build"
  memory = 2048
  vcpu   = 2

  disk {
    volume_id = libvirt_volume.build_disk.id
  }

  network_interface {
    network_name = "default"
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }
}

resource "libvirt_volume" "build_disk" {
  name   = "image-factory-build.qcow2"
  pool   = "default"
  size   = 20
  format = "qcow2"
}
```

Run it:

```bash
cd src/terraform
terraform init
terraform apply -var libvirt_uri=qemu:///system
```

## Example: Amazon EC2 (cloud)

```hcl
# src/terraform/instances/aws/main.tf
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-24.04-amd64-server-*"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_instance" "build" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  key_name      = var.key_name

  tags = {
    Purpose = "image-factory-build"
  }
}
```

Credentials come from standard environment variables (`AWS_ACCESS_KEY_ID`, etc.) — never hard-coded.

## Backend

State is stored locally by default. For team use, copy `backend.tf.example` to `backend.tf` and configure S3/GCS/Azure Blob/HTTP or Terraform Cloud.

## Terragrunt (optional)

`terragrunt.hcl` lets you wrap Terraform with per-environment variable files. It is optional — plain `terraform` works fine.

```hcl
# terragrunt.hcl example
terraform {
  source = "."
}

inputs = {
  region  = var.region
  os      = var.os
}
```

## Variables

| Variable | Description | Default |
|---|---|---|
| `os` | Operating system to build | `ubuntu-24.04` |
| `instance_type` | Build instance size | `t3.medium` / `2 vCPU` |
| `region` | Cloud region | `us-east-1` |
| `admin_user` | Non-root user created in image | `omniimage` |
| `vault_addr` | Vault address for secrets | `http://localhost:8200` |

## Cloud + VM parity

The same `variables.tf` feeds both cloud and local builds. Switching from AWS to Libvirt means changing the provider block and instance resources — the Ansible roles and Packer templates remain identical.
