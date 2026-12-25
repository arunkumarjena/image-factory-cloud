# Contributing

Thank you for contributing to OmniImage Factory. This project is intentionally **vendor-neutral and cloud-agnostic**. Please keep it that way.

## Ground rules

1. **No Stellantis or vendor-specific content.** No `inetpsa.com`, `stla-shx06`, Stellantis logos, Stellantis container registries, or Stellantis AWS accounts anywhere.
2. **No cloud lock-in.** Do not hard-code AWS account IDs, regions, AMIs, Azure resource groups, GCP projects, or OpenStack tenants. Providers are selected via variables and builder choice.
3. **No secrets in git.** Never commit `VAULT_TOKEN`, unseal keys, root tokens, cloud credentials, or `.env` files with real values.
4. **Tests first.** New Ansible roles need Molecule scenarios. New Packer builders need a local (QEMU/Docker) validation path.
5. **Documentation first.** User-facing changes must update `docs/` and `mkdocs.yml` nav.

## How to contribute

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/your-change`
3. Make your change
4. Run checks: `ansible-lint`, `yamllint`, `packer fmt`, `terraform fmt`, `molecule test`
5. Open a pull request. Maintainers review and merge after checks pass.

## Repository layout (reminder)

```
omniimage-factory/
├── README.md
├── LICENSE            # MIT
├── mkdocs.yml
├── docs/              # documentation
├── src/               # framework: terraform, packer, ansible, k8s, docker, scripts
├── workspace/         # products and collections built on top
├── docker-compose.yml # local offline stack
└── .github/workflows/ # CI (local kind cluster by default)
```

## Releasing

- Releases are created via GitHub Releases, not manual tags.
- Collection versions follow semantic versioning and are published to Ansible Galaxy.
- Docker images are versioned by git tag.

## Code of conduct

Be respectful, inclusive, and patient with newcomers. This is an open-source project maintained by volunteers.

## License

[MIT](./LICENSE) — contributions are licensed under the same terms.
