# Ansible

OmniImage Factory provisions images with **Ansible**. Roles are distributed as the **`omnifactory.omni_image`** Ansible Galaxy collection and are intentionally provider-agnostic — the same playbook builds a public-cloud AMI and a local QCOW2/VMware image.

## Collection layout

```
src/ansible/collections/omnifactory/omni_image/
├── galaxy.yml                # collection metadata
├── README.md
├── plugins/
│   └── lookup/
│       └── vault_kv2.py      # optional Vault kv2 lookup helper
├── roles/
│   ├── base/                 # users, SSH, packages, users, baseline hardening
│   ├── harden/               # CIS-aligned hardening (firewall, sysctl, sshd)
│   ├── docker/               # Docker engine + daemon config
│   ├── vault/                # Vault agent / client configuration
│   └── firstboot/            # first-login / cloud-init compatible setup
├── playbooks/
│   ├── build-image.yml       # invoked by Packer
│   ├── vault-setup.yml       # configures Vault client inside an image
│   └── firstboot.yml         # runs at first boot of a provisioned VM
├── tests/
│   └── molecule/             # molecule scenarios per role
└── requirements.yml          # collection dependencies (ansible.builtin, community.general, ...)
```

## Galaxy publication

```bash
# Build the collection archive
cd src/ansible/collections/omnifactory/omni_image
ansible-galaxy collection build

# Publish to a Galaxy server (Ansible Galaxy, Automation Hub, or a private server)
ansible-galaxy collection publish omnifactory-omni_image-1.0.0.tar.gz \
  --token ${{ secrets.GALAXY_TOKEN }}
```

Consume it in a product:

```yaml
# requirements.yml
collections:
  - name: omnifactory.omni_image
    version: ">=1.0.0"
```

```bash
ansible-galaxy collection install -r requirements.yml
```

## Base role

The `base` role is the only role every image receives. It does not reference any cloud:

- Creates a non-root admin user (`omniimage` by default, overridable)
- Configures SSH (disables root password login, allows key auth)
- Installs OS packages via `apt`/`dnf`/`apk` (distro-agnostic)
- Sets timezone, locale, and hostname
- Reads secrets from Vault (via environment-provided `VAULT_ADDR`/`VAULT_TOKEN`)

Example invocation from Packer:

```hcl
provisioner "ansible" {
  playbook_file = "ansible/playbooks/build-image.yml"
  extra_vars = {
    admin_user = "omniimage"
    vault_addr = env.VAULT_ADDR
  }
}
```

## Vault integration

Secrets are fetched at provisioning time from Vault, never baked into the image:

```yaml
- name: Read package token from Vault
  ansible.builtin.set_fact:
    token: "{{ lookup('community.hashi_vault.kv2', 'secret/omniimage/base',
                      url=lookup('env','VAULT_ADDR'),
                      token=lookup('env','VAULT_TOKEN'))
                  .data.data.package_repo_token }}"
```

## Molecule testing

Roles are unit-tested with Molecule. Run locally without cloud:

```bash
cd src/ansible/collections/omnifactory/omni_image
molecule test -s base
molecule test -s harden
```

Molecule scenarios use `podman` or `docker` instances so no hypervisor is required.

## Writing a new role

1. `ansible-galaxy role init roles/<name>` inside the collection
2. Add a Molecule scenario under `tests/molecule/<name>/`
3. Keep tasks distro-agnostic (use `ansible.builtin.package` or `package` module facts)
4. Never reference AWS/Azure/GCP resources, AMIs, or cloud metadata inside a role

## Linting

```bash
ansible-lint src/ansible/
yamllint src/ansible/
```
