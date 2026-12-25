# OmniImage Factory - Amazon EC2 build instance (cloud example)
#
# Requires AWS credentials: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_REGION
# No AWS account IDs or AMIs are hard-coded; the source AMI is looked up by owner/name.
#
# Usage:
#   cd src/terraform
#   terraform init
#   terraform apply -var-file=instances/aws/terraform.tfvars.example

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (public, not Stellantis-specific)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-24.04-amd64-server-*"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "build" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = var.ssh_public_key  # simplified example

  tags = {
    Name        = "image-factory-build"
    Purpose     = "image-build"
    OS          = var.os
    ManagedBy   = "omniimage-factory"
  }
}

output "instance_id" {
  value = aws_instance.build.id
}

output "public_ip" {
  value = aws_instance.build.public_ip
}
