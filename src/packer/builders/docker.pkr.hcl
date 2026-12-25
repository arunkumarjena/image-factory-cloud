# OmniImage Factory - Docker / OCI image builder
#
# Builds a container image with Packer + Ansible. Same playbook as VM builds.
#
# Usage:
#   ./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
#     -var base_image=ubuntu:24.04 \
#     -var image_tag=localhost:5000/image-factory:latest

packer {
  required_plugins {
    docker = { version = ">= 1.0.0" source = "github.com/hashicorp/docker" }
  }
}

variable "base_image" {
  type    = string
  default = "ubuntu:24.04"
}

variable "image_tag" {
  type    = string
  default = "localhost:5000/image-factory:latest"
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

source "docker" "base" {
  image      = var.base_image
  commit     = true
  tag        = var.image_tag
  login      = true

  # Run Ansible inside the container via SSH (docker provisioner starts sshd)
  ssh_username = "root"
  ssh_password = "root"
  ssh_timeout  = "10m"
}

build {
  sources = ["source.docker.base"]

  provisioner "ansible" {
    playbook_file = "../ansible/playbooks/build-image.yml"
    user          = "root"
    password      = "root"
    extra_vars = {
      base_image  = var.base_image
      admin_user  = var.admin_user
      vault_addr  = var.vault_addr
      vault_token = var.vault_token
    }
  }

  post-processor "docker-tag" {
    repository = var.image_tag
    tag        = "latest"
  }
}
