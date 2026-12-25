# Docker Images

Docker (OCI) images are first-class artifacts in OmniImage Factory. They are built with the **same Packer + Ansible pipeline** used for AMI and VM images, so a single source of truth produces VM images, cloud images, and container images.

## How it works

Packer's `docker` builder:

1. Starts a container from a base image (e.g. `ubuntu:24.04`)
2. Runs the Ansible provisioner against the live container
3. Commits the container and tags the result
4. Pushes to any OCI-compatible registry

## Build a Docker image

```bash
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var base_image=ubuntu:24.04 \
  -var image_tag=localhost:5000/my-app:1.0.0
```

Example Packer template:

```hcl
# src/packer/builders/docker.pkr.hcl
packer {
  required_plugins {
    docker = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/docker"
    }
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

source "docker" "base" {
  image      = var.base_image
  commit     = true
  tag        = var.image_tag
  login      = true
  ...
}

build {
  sources = ["source.docker.base"]

  provisioner "ansible" {
    playbook_file = "../ansible/playbooks/build-image.yml"
    ...
  }

  post-processor "docker-tag" {
    repository = var.image_tag
  }
}
```

## Local registry

`docker compose` starts a local OCI registry on `localhost:5000`. Use it for offline development:

```bash
docker compose up -d registry

# Push to local registry
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var image_tag=localhost:5000/my-app:dev

# Run it
docker run --rm localhost:5000/my-app:dev
```

## Push to any registry

Because the image tag is a variable, you can target Docker Hub, GHCR, ECR Public, ACR, GAR, or a private registry without changing the template:

```bash
./src/scripts/if-packer build src/packer/builders/docker.pkr.hcl \
  -var image_tag=ghcr.io/my-org/my-app:1.0.0
```

Provide registry credentials via `DOCKERHUB_LOGIN`/`DOCKERHUB_PASSWORD` or the builder's `config.json` auth — never committed to git.

## Ansible in containers

The Ansible playbook runs inside the container with `ansible-connection=docker` or via the Packer docker provisioner's built-in SSH. Use the same roles as VM builds:

```yaml
# ansible/playbooks/build-image.yml
- hosts: all
  become: true
  roles:
    - omnifactory.omni_image.base
    - omnifactory.omni_image.harden
    - omnifactory.omni_image.docker
```

## Verifying the image

```bash
docker run --rm localhost:5000/my-app:latest \
  /usr/bin/healthcheck
```

See [local-testing.md](local-testing.md) for end-to-end verification without pushing to a public registry.
