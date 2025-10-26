# Outputs do módulo de ambiente

output "network" {
  description = "Informações da rede do ambiente"
  value = {
    name = docker_network.environment_network.name
    subnet = var.subnet_cidr
    id = docker_network.environment_network.id
  }
}

output "database_container" {
  description = "Informações do container do banco de dados"
  value = {
    name = docker_container.database.name
    id = docker_container.database.id
    ip = cidrhost(var.subnet_cidr, 10)
    port = var.environment == "dev" ? 5432 : var.environment == "staging" ? 5433 : 5434
  }
}

output "app_containers" {
  description = "Informações dos containers da aplicação"
  value = [
    for i in range(var.instance_count) : {
      name = docker_container.app_containers[i].name
      id = docker_container.app_containers[i].id
      ip = cidrhost(var.subnet_cidr, 20 + i)
      port = var.environment == "dev" ? 3001 + i : var.environment == "staging" ? 3011 + i : 3021 + i
    }
  ]
}

output "monitoring_container" {
  description = "Informações do container de monitoramento (se existir)"
  value = var.environment == "prod" || var.environment == "staging" ? {
    name = docker_container.monitoring[0].name
    id = docker_container.monitoring[0].id
    ip = cidrhost(var.subnet_cidr, 30)
    port = var.environment == "staging" ? 9091 : 9092
  } : null
}

output "logging_container" {
  description = "Informações do container de logging (se existir)"
  value = var.environment == "prod" ? {
    name = docker_container.logging[0].name
    id = docker_container.logging[0].id
    ip = cidrhost(var.subnet_cidr, 40)
    port = 5044
  } : null
}

output "environment_info" {
  description = "Resumo do ambiente"
  value = {
    environment = var.environment
    instance_size = var.instance_size
    instance_count = var.instance_count
    memory_limit = var.memory_limit
    cpu_limit = var.cpu_limit
    network_name = var.network_name
    subnet_cidr = var.subnet_cidr
  }
}
