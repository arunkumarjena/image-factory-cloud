# OmniImage Factory - Packer shared variables
#
# Pass values with -var on the CLI or a .pkrvars.hcl file.
# Secrets (vault_token) come from environment variables, never committed.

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

variable "image_tag" {
  type    = string
  default = "localhost:5000/image-factory:latest"
}

variable "base_image" {
  type    = string
  default = "ubuntu:24.04"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "ssh_username" {
  type    = string
  default = "packer"
}
