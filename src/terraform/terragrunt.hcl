# OmniImage Factory - Terragrunt wrapper (optional)
#
# terragrunt.hcl lets you manage per-environment variable files.
# Plain `terraform` works without this file.

terraform {
  source = "."
}

inputs = {
  os            = "ubuntu-24.04"
  admin_user    = "omniimage"
  instance_type = "t3.medium"
  region        = "us-east-1"
  vault_addr    = "http://localhost:8200"
}
