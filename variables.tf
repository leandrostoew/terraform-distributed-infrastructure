# Variáveis globais
variable "project_name" {
  description = "Nome do projeto"
  type        = string
  default     = "rocketseat-docker-challenge"
}

variable "region" {
  description = "Região onde os recursos serão criados"
  type        = string
  default     = "local"
}

# Variáveis para configuração de instâncias
variable "instance_sizes" {
  description = "Tamanhos de instância por ambiente"
  type = map(object({
    memory = string
    cpu    = string
    count  = number
  }))
  default = {
    small = {
      memory = "512m"
      cpu    = "0.5"
      count  = 1
    }
    medium = {
      memory = "1g"
      cpu    = "1.0"
      count  = 2
    }
    large = {
      memory = "2g"
      cpu    = "2.0"
      count  = 3
    }
  }
}

# Variáveis de rede
variable "network_configs" {
  description = "Configurações de rede por ambiente"
  type = map(object({
    subnet_cidr = string
    network_name = string
  }))
  default = {
    dev = {
      subnet_cidr = "172.20.1.0/24"
      network_name = "dev_network"
    }
    staging = {
      subnet_cidr = "172.20.2.0/24"
      network_name = "staging_network"
    }
    prod = {
      subnet_cidr = "172.20.3.0/24"
      network_name = "prod_network"
    }
  }
}

# Variáveis de ambiente específicas
variable "environment_configs" {
  description = "Configurações específicas por ambiente"
  type = map(object({
    node_env = string
    debug = string
    log_level = string
    database_url = string
  }))
  default = {
    dev = {
      node_env = "development"
      debug = "true"
      log_level = "debug"
      database_url = "postgresql://dev_user:dev_pass@dev_db:5432/dev_db"
    }
    staging = {
      node_env = "staging"
      debug = "false"
      log_level = "info"
      database_url = "postgresql://staging_user:staging_pass@staging_db:5432/staging_db"
    }
    prod = {
      node_env = "production"
      debug = "false"
      log_level = "warn"
      database_url = "postgresql://prod_user:prod_pass@prod_db:5432/prod_db"
    }
  }
}
