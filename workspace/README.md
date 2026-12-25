# OmniImage Factory - workspace

The `workspace/` directory is where **you** build products and collections on top
of the framework. It is intentionally empty except for examples — add your own
products, collections, and overrides here.

## Layout

```
workspace/
├── collections/          # your Ansible Galaxy collections
│   └── omnifactory/
│       └── omni_image/
├── products/             # your image products
│   └── example-ubuntu/
│       ├── config.json       # product inputs consumed by Terraform + Packer
│       ├── playbook.yml      # product-specific Ansible playbook
│       └── requirements.yml  # collection dependencies
└── README.md             # this file
```

## Adding a product

1. Create `workspace/products/<name>/`
2. Add `config.json` — product inputs (os, admin_user, image_tag, vault_addr)
3. Add `playbook.yml` — product-specific Ansible roles on top of `base`
4. Add `requirements.yml` — collections needed by this product

The same `config.json` is consumed by both Terraform (build target) and Packer
(image build inputs), keeping product definition in one place.

## Adding a collection

Develop your collection under `workspace/collections/<namespace>/<name>/` and
publish it to Ansible Galaxy or a private Galaxy server.

## Principles

- Products extend the framework roles; they do not replace them.
- No vendor-specific cloud accounts, registries, or AMIs in product configs.
- Secrets come from Vault, not from product config files.
