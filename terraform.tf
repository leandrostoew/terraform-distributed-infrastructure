# Configuração do Terraform
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
  
  # Backend local (pode ser alterado para S3, GCS, etc. em produção)
  backend "local" {
    path = "terraform.tfstate"
  }
}

# Provider Docker
provider "docker" {
  host = "unix:///var/run/docker.sock"
}
