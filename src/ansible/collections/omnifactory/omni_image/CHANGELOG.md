---
# OmniImage Factory collection changelog

## 1.0.0

### Added
- Initial release of omnifactory.omni_image collection
- base role: users, SSH, packages, timezone, hostname
- harden role: firewall, sysctl, sshd hardening
- docker role: Docker engine and daemon configuration
- vault role: HashiCorp Vault client configuration
- firstboot role: first-login setup
- build-image.yml and vault-setup.yml playbooks
- Molecule test scenarios for base role
