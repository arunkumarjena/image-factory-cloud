# OmniImage Factory - Amazon AMI builder (cloud example)
#
# Requires AWS credentials. No AMI IDs or account IDs hard-coded; the source
# AMI is resolved by owner + name filter at build time.
#
# Usage:
#   ./src/scripts/if-packer build src/packer/builders/amazon.pkr.hcl \
#     -var region=us-east-1

packer {
  required_plugins {
    amazon = { version = ">= 1.3.0" source = "github.com/hashicorp/amazon" }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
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

source "amazon-ebs" "ubuntu" {
  ami_name      = "image-factory-ubuntu-{{ timestamp }}"
  instance_type = "t3.medium"
  region        = var.region

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"] # Canonical (public)
  }

  ssh_username = "ubuntu"

  run_tags = {
    Purpose = "image-factory-build"
  }
}

build {
  sources = ["source.amazon-ebs.ubuntu"]

  provisioner "ansible" {
    playbook_file = "../ansible/playbooks/build-image.yml"
    user          = "ubuntu"
    extra_vars = {
      admin_user  = var.admin_user
      vault_addr  = var.vault_addr
      vault_token = var.vault_token
    }
  }
}
