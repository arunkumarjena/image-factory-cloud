# OmniImage Factory - Terraform README

# Terraform in OmniImage Factory

This directory provisions the **build targets** — temporary instances/VMs that
Packer uses to create images. It is cloud-agnostic: enable only the providers
you need in `providers.tf`.

## Layout

```
src/terraform/
├── providers.tf              # enable aws / azurerm / google / libvirt / vsphere ...
├── variables.tf              # shared inputs (os, admin_user, vault_addr, ...)
├── terragrunt.hcl            # optional per-environment wrapper
├── backend.tf.example        # copy to backend.tf for remote state
├── outputs.tf
├── instances/
│   ├── libvirt/              # local KVM/QEMU build VM (offline)
│   └── aws/                  # Amazon EC2 build instance (cloud example)
└── README.md                 # this file
```

## Offline local build (recommended for development)

```bash
cd src/terraform
cp instances/libvirt/terraform.tfvars.example instances/libvirt/terraform.tfvars
terraform init
terraform apply -var-file=instances/libvirt/terraform.tfvars
```

## Cloud build (AWS example)

```bash
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_REGION=us-east-1
cp instances/aws/terraform.tfvars.example instances/aws/terraform.tfvars
terraform init
terraform apply -var-file=instances/aws/terraform.tfvars
```

## Principles

- No cloud credentials or account IDs are committed.
- Providers are opt-in via `providers.tf`.
- The same `variables.tf` feeds cloud and local builds for parity.
