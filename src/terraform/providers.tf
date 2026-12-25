# OmniImage Factory - Terraform providers
#
# Cloud-agnostic: enable ONLY the providers you need.
# No provider is hard-coded. This keeps the project free of any vendor assumption.
#
# Copy backend.tf.example to backend.tf to configure remote state.

terraform {
  required_version = ">= 1.6"

  required_providers {
    # Public cloud (enable only what you use)
    aws    = { source  = "hashicorp/aws"    }
    azurerm = { source = "hashicorp/azurerm" }
    google  = { source = "hashicorp/google"  }
    openstack = { source = "terraform-provider-openstack/openstack" }

    # Local VM / hypervisor
    libvirt = { source = "dmacvicar/libvirt" }
    vsphere = { source = "hashicorp/vsphere" }
  }
}
