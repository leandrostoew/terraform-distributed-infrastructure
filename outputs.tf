# Outputs para ambiente de desenvolvimento
output "dev_environment" {
  description = "Informações do ambiente de desenvolvimento"
  value = {
    app_containers = module.dev_environment.app_containers
    database_container = module.dev_environment.database_container
    network = module.dev_environment.network
    environment = "dev"
  }
}

# Outputs para ambiente de staging
output "staging_environment" {
  description = "Informações do ambiente de staging"
  value = {
    app_containers = module.staging_environment.app_containers
    database_container = module.staging_environment.database_container
    network = module.staging_environment.network
    environment = "staging"
  }
}

# Outputs para ambiente de produção
output "prod_environment" {
  description = "Informações do ambiente de produção"
  value = {
    app_containers = module.prod_environment.app_containers
    database_container = module.prod_environment.database_container
    network = module.prod_environment.network
    environment = "prod"
  }
}

# Output do load balancer
output "load_balancer" {
  description = "Informações do load balancer"
  value = {
    container_name = docker_container.nginx_lb.name
    external_port = "8080"
    internal_port = "80"
  }
}

# Output consolidado de todos os ambientes
output "all_environments" {
  description = "Resumo de todos os ambientes"
  value = {
    dev = module.dev_environment
    staging = module.staging_environment
    prod = module.prod_environment
    load_balancer = {
      name = docker_container.nginx_lb.name
      port = "8080"
    }
  }
}
