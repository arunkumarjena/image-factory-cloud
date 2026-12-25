# OmniImage Factory - Libvirt local build VM
#
# Offline, no cloud. Builds a local KVM/QEMU VM that Packer provisions
# into a QCOW2 image. Requires libvirt + KVM on the host.
#
# Usage:
#   cd src/terraform
#   terraform init -var-file=libvirt.tfvars
#   terraform apply -var-file=libvirt.tfvars

locals {
  vm_name   = "image-factory-build"
  vm_memory = 2048
  vm_vcpu   = 2
}

resource "libvirt_volume" "build_disk" {
  name   = "${local.vm_name}.qcow2"
  pool   = "default"
  size   = var.build_disk_size_gb * 1024 * 1024 * 1024
  format = "qcow2"
}

resource "libvirt_domain" "build_vm" {
  name   = local.vm_name
  memory = local.vm_memory
  vcpu   = local.vm_vcpu

  disk {
    volume_id = libvirt_volume.build_disk.id
  }

  network_interface {
    network_name = "default"
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }

  # Cloud-init drive passes the SSH key and hostname without cloud metadata
  cloudinit = data.libvirt_cloudinit_drive.build_config.id
}

data "libvirt_cloudinit_drive" "build_config" {
  name = "${local.vm_name}-cloudinit.iso"

  pool = "default"

  user_data = <<-EOF
#cloud-config
users:
  - name: ${var.admin_user}
    ssh_authorized_keys:
      - ${file(var.ssh_public_key)}
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    shell: /bin/bash
ssh_pwauth: false
disable_root: true
EOF
  metadata = <<-EOF
instance-id: ${local.vm_name}
local-hostname: ${local.vm_name}
EOF
}

output "vm_name" {
  value = libvirt_domain.build_vm.name
}

output "vm_ip" {
  value = libvirt_domain.build_vm.network_interface.0.addresses.0
}
