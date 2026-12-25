# OmniImage Factory - shared Terraform variables
#
# These variables feed both cloud and local VM builds.
# Packer and Ansible consume the same values for parity.

variable "os" {
  description = "Operating system to build"
  type        = string
  default     = "ubuntu-24.04"
}

variable "admin_user" {
  description = "Non-root admin user created in the image"
  type        = string
  default     = "omniimage"
}

variable "instance_type" {
  description = "Build instance / VM size"
  type        = string
  default     = "t3.medium"
}

variable "region" {
  description = "Cloud region (ignored for local hypervisors)"
  type        = string
  default     = "us-east-1"
}

variable "vault_addr" {
  description = "Vault address for secrets"
  type        = string
  default     = "http://localhost:8200"
}

variable "vault_token" {
  description = "Vault token (sensitive, never commit)"
  type        = string
  sensitive   = true
  default     = ""
}

variable "ssh_public_key" {
  description = "SSH public key injected into images"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "image_tag" {
  description = "Docker/OCI image tag"
  type        = string
  default     = "localhost:5000/image-factory:latest"
}

variable "libvirt_uri" {
  description = "Libvirt connection URI"
  type        = string
  default     = "qemu:///system"
}

variable "build_disk_size_gb" {
  description = "Build VM disk size in GB"
  type        = number
  default     = 20
}
