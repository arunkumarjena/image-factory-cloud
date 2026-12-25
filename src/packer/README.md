# Packer in OmniImage Factory

Packer builds **AMIs, VM images, and Docker images** from the same Ansible
playbooks. It is cloud-agnostic: choose the builder plugin for your target.

## Layout

```
src/packer/
├── plugins.pkr.hcl         # required builder plugins (run `packer init`)
├── variables.pkr.hcl       # shared input variables
├── build.pkr.hcl           # common build block reference
├── builders/
│   ├── qemu.pkr.hcl        # QEMU/Libvirt QCOW2 (offline)
│   ├── docker.pkr.hcl      # Docker/OCI image
│   ├── amazon.pkr.hcl      # Amazon AMI (cloud example)
│   ├── azure.pkr.hcl       # Azure image (optional)
│   ├── googlecompute.pkr.hcl # GCP image (optional)
│   ├── openstack.pkr.hcl   # OpenStack image (optional)
│   └── vmware-iso.pkr.hcl  # VMware VMDK/OVA (optional)
└── README.md               # this file
```

## Build a local QCOW2 image (offline)

```bash
cd src/packer
packer init plugins.pkr.hcl
packer build builders/qemu.pkr.hcl \
  -var os=ubuntu-24.04 \
  -var vault_addr=http://localhost:8200 \
  -var vault_token=$VAULT_TOKEN
```

The output QCOW2 lands in `build/output/`.

## Build a Docker image

```bash
packer build builders/docker.pkr.hcl \
  -var base_image=ubuntu:24.04 \
  -var image_tag=localhost:5000/image-factory:latest
```

## Build an Amazon AMI (cloud)

```bash
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
packer build builders/amazon.pkr.hcl \
  -var region=us-east-1
```

## Principles

- No AMI IDs, account IDs, or regions are hard-coded.
- Builder selection drives the target cloud/hypervisor — no code changes.
- The same Ansible playbook provisions every output format.
