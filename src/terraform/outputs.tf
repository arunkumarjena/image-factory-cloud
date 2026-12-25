# OmniImage Factory - Terraform outputs

output "build_instance_id" {
  description = "ID of the build instance/VM"
  value       = var.instance_id_placeholder
}

output "image_artifact" {
  description = "Path or reference to the built image artifact"
  value       = var.image_tag
}

output "vault_addr" {
  description = "Vault address used for secrets"
  value       = var.vault_addr
}

variable "instance_id_placeholder" {
  type    = string
  default = "set by provider module"
}

variable "image_tag" {
  type    = string
  default = "localhost:5000/image-factory:latest"
}
