# OmniImage Factory - QEMU / Libvirt local VM image (offline)
#
# Builds a QCOW2 image from an Ubuntu cloud image using QEMU.
# No cloud account required.
#
# Usage:
#   ./src/scripts/if-packer build src/packer/builders/qemu.pkr.hcl \
#     -var os=ubuntu-24.04

packer {
  required_plugins {
    qemu = { version = ">= 1.0.0" source = "github.com/hashicorp/qemu" }
  }
}

variable "os" {
  type    = string
  default = "ubuntu-24.04"
}

variable "admin_user" {
  type    = string
  default = "omniimage"
}

variable "vault_addr" {
  type    = string
  default = "http://localhost:8200"
}

variable "vault_token" {
  type      = string
  sensitive = true
  default   = ""
}

source "qemu" "ubuntu" {
  type_name = "qemu"

  # Ubuntu cloud image (official, public). Swap for any distro cloud image.
  iso_url      = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  iso_checksum = "sha256:PLACEHOLDER"  # set per release; verify before build
  iso_url_checksum_type = "sha256"

  ssh_username = "ubuntu"
  ssh_password = "ubuntu"
  ssh_timeout  = "10m"

  vm_name = "image-factory-${os}"
  memory  = 2048
  cpus    = 2

  disk {
    size = "20G"
    format = "qcow2"
  }

  accelerator = "kvm"
  nic {
    network = "default"
    model = "virtio"
  }

  # Disable cloud-init so Ansible is the single provisioner
  qemuargs = [
    ["-serial", "stdio"],
    ["-display", "none"],
  ]
}

build {
  sources = ["source.qemu.ubuntu"]

  provisioner "ansible" {
    playbook_file = "../ansible/playbooks/build-image.yml"
    user          = "ubuntu"
    password      = "ubuntu"
    extra_vars = {
      os          = var.os
      admin_user  = var.admin_user
      vault_addr  = var.vault_addr
      vault_token = var.vault_token
    }
  }

  post-processor "compress" {
    format = "qcow2"
    output = "build/output/image-factory-{{ .Os }}-{{ timestamp }}.qcow2"
  }
}
