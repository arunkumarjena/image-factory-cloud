# OmniImage Factory - Packer plugins
#
# Declare only the builder plugins you use. Packer resolves them from the
# Packer plugin registry (the Packer equivalent of Galaxy).
#
# Run: packer init plugins.pkr.hcl

packer {
  required_plugins {
    # Local VM builders (offline capable)
    qemu   = { version = ">= 1.0.0"  source = "github.com/hashicorp/qemu"   }
    vmware = { version = ">= 1.0.0"  source = "github.com/hashicorp/vmware" }

    # Public cloud builders (enable as needed)
    amazon   = { version = ">= 1.3.0"  source = "github.com/hashicorp/amazon"   }
    azurerm  = { version = ">= 1.0.0"  source = "github.com/hashicorp/azurerm" }
    google   = { version = ">= 1.0.0"  source = "github.com/hashicorp/google"  }
    openstack = { version = ">= 1.0.0" source = "github.com/hashicorp/openstack" }

    # Container images
    docker   = { version = ">= 1.0.0"  source = "github.com/hashicorp/docker" }
  }
}
