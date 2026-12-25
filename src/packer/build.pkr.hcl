# OmniImage Factory - common Packer build block
#
# Shared provisioner/post-processor overrides that every builder template can
# reference via `build { ... }`. Kept minimal so templates stay explicit.

locals {
  ansible_playbook = "../ansible/playbooks/build-image.yml"
}

# Example inclusion pattern for a builder template:
#
# build {
#   sources = ["source.qemu.ubuntu"]
#
#   provisioner "ansible" {
#     playbook_file = local.ansible_playbook
#     extra_vars = {
#       vault_addr = var.vault_addr
#       admin_user = var.admin_user
#     }
#   }
#
#   post-processor "compress" {
#     format = "qcow2"
#   }
# }
