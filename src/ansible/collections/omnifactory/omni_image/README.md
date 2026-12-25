# omnifactory.omni_image

Cloud-agnostic Ansible collection for building **AMI, VM, and Docker images**.

The same roles provision public-cloud instances (Amazon EC2, Azure, GCP,
OpenStack) and local hypervisors (Libvirt/KVM, VMware, QEMU) — plus Docker
containers. No cloud-specific facts (AMI IDs, instance IDs, security groups)
are referenced inside any role.

## Roles

| Role | Purpose |
|---|---|
| `base` | Users, SSH, packages, timezone, hostname — every image gets this |
| `harden` | CIS-aligned hardening (firewall, sysctl, sshd) |
| `docker` | Docker engine + daemon configuration |
| `vault` | Vault agent / client configuration |
| `firstboot` | First-login / cloud-init compatible setup |

## Playbooks

- `playbooks/build-image.yml` — invoked by Packer to provision a build target
- `playbooks/vault-setup.yml` — configures the Vault client inside an image

## Installation

```bash
# From Ansible Galaxy
ansible-galaxy collection install omnifactory.omni_image

# From this source tree
ansible-galaxy collection install src/ansible/collections/omnifactory/omni_image
```

## Usage (from Packer)

```hcl
provisioner "ansible" {
  playbook_file = "collections/omnifactory/omni_image/playbooks/build-image.yml"
  extra_vars = {
    admin_user = "omniimage"
    vault_addr = "http://localhost:8200"
  }
}
```

## Secrets

Secrets come from HashiCorp Vault via the `community.hashi_vault` lookup.
`VAULT_ADDR` and `VAULT_TOKEN` are supplied through environment variables —
never committed to git.

## Testing

Roles are tested with Molecule using Docker/Podman instances (no cloud):

```bash
molecule test -s base
molecule test -s harden
```

## License

MIT
