# Módulo de ambiente - reutilizável para dev, staging e prod

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Rede específica do ambiente
resource "docker_network" "environment_network" {
  name = var.network_name
  driver = "bridge"
  
  ipam_config {
    subnet = var.subnet_cidr
  }
}

# Container do banco de dados
resource "docker_container" "database" {
  name  = "${var.environment}_database"
  image = "postgres:15-alpine"
  
  env = [
    "POSTGRES_DB=${var.environment}_db",
    "POSTGRES_USER=${var.environment}_user",
    "POSTGRES_PASSWORD=${var.environment}_pass"
  ]
  
  networks_advanced {
    name = docker_network.environment_network.name
    ipv4_address = cidrhost(var.subnet_cidr, 10)
  }
  
  ports {
    internal = 5432
    external = var.environment == "dev" ? 5432 : var.environment == "staging" ? 5433 : 5434
  }
  
  volumes {
    host_path      = "/home/leandro/Projetos/Rocketseat/Docker/Terraform/modules/environment/data/${var.environment}"
    container_path = "/var/lib/postgresql/data"
  }
  
  restart = "unless-stopped"
}

# Containers da aplicação
resource "docker_container" "app_containers" {
  count = var.instance_count
  name  = "${var.environment}_app_${count.index + 1}"
  image = "node:18-alpine"
  
  command = [
    "sh", "-c",
    "npm install -g http-server && http-server /app -p 3000 -a 0.0.0.0"
  ]
  
  env = [
    for key, value in var.app_env_vars : "${key}=${value}"
  ]
  
  networks_advanced {
    name = docker_network.environment_network.name
    ipv4_address = cidrhost(var.subnet_cidr, 20 + count.index)
  }
  
  ports {
    internal = 3000
    external = var.environment == "dev" ? 3001 + count.index : var.environment == "staging" ? 3011 + count.index : 3021 + count.index
  }
  
  volumes {
    host_path      = "/home/leandro/Projetos/Rocketseat/Docker/devops-docker-containers"
    container_path = "/app"
  }
  
  restart = "unless-stopped"
  
  depends_on = [docker_container.database]
}

# Container de monitoramento (apenas para prod e staging)
resource "docker_container" "monitoring" {
  count = var.environment == "prod" || var.environment == "staging" ? 1 : 0
  name  = "${var.environment}_monitoring"
  image = "prom/prometheus:latest"
  
  networks_advanced {
    name = docker_network.environment_network.name
    ipv4_address = cidrhost(var.subnet_cidr, 30)
  }
  
  ports {
    internal = 9090
    external = var.environment == "staging" ? 9091 : 9092
  }
  
  volumes {
    host_path      = "/home/leandro/Projetos/Rocketseat/Docker/Terraform/modules/environment/monitoring/prometheus.yml"
    container_path = "/etc/prometheus/prometheus.yml"
  }
  
  restart = "unless-stopped"
}

# Container de logs (apenas para prod)
resource "docker_container" "logging" {
  count = var.environment == "prod" ? 1 : 0
  name  = "${var.environment}_logging"
  image = "elastic/logstash:8.8.0"
  
  networks_advanced {
    name = docker_network.environment_network.name
    ipv4_address = cidrhost(var.subnet_cidr, 40)
  }
  
  ports {
    internal = 5044
    external = 5044
  }
  
  restart = "unless-stopped"
}
