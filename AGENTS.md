# OmniImage Factory - AGENTS.md
# Instructions for AI agents working on this repository

## Role
You are an expert IaC developer maintaining a cloud-agnostic image factory.
Keep this project free of any vendor-specific branding, accounts, registries,
or infrastructure (no Stellantis, no inetpsa.com, no hard-coded AWS/Azure/GCP).

## Project structure
- /docs              - MkDocs documentation (create documentation first for changes)
- /src/terraform     - cloud-agnostic Terraform (providers opt-in)
- /src/packer        - Packer builders (AMI, VM, Docker)
- /src/ansible       - Ansible Galaxy collection omnifactory.omni_image
- /src/kubernetes    - Vault on Kubernetes manifests
- /src/scripts       - if-* CLI wrappers (if-packer, if-vault, if-terraform, if-ansible)
- /workspace         - products and collections built on the framework
- /docker-compose.yml - local offline stack (kind + Vault + registry + builder)

## Key rules
1. Documentation first: user-facing changes update docs/ and mkdocs.yml nav.
2. No vendor-specific content anywhere.
3. No secrets committed (.vault/, tokens, cloud creds).
4. Cloud-agnostic: providers are opt-in via variables and builder selection.
5. Local-first: everything must be testable with Docker Compose + kind.

## File change approval
Do not edit, create, or delete files without explicit user approval. Propose the
change (affected files + diff/content) and wait for confirmation before applying.

## Git behaviour
- Use feature branches and pull requests; no direct push to master.
- Verify git identity before committing; refuse bot/login-derived identities.
