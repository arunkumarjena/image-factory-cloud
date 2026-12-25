# Example product: example-ubuntu

A reference product showing how to build on top of the OmniImage Factory
framework.

## Files

- `config.json` — product inputs (os, admin_user, image_tag, vault_addr, builder)
- `playbook.yml` — product-specific Ansible roles layered over the framework
- `requirements.yml` — Ansible Galaxy collection dependencies

## Build

```bash
# Build with the QEMU/Libvirt builder (offline)
./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04 \
  -var image_tag=localhost:5000/example-ubuntu:latest \
  --var-file workspace/products/example-ubuntu/config.json
```

## Principles

- Product config is the single source of truth for both Terraform and Packer.
- No cloud credentials, account IDs, or AMI IDs in product files.
- Secrets come from Vault.
