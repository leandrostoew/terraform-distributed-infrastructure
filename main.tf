# Configuração principal da infraestrutura

# Módulo para ambiente de desenvolvimento
module "dev_environment" {
  source = "./modules/environment"
  
  environment = "dev"
  instance_size = "small"
  instance_count = 1
  memory_limit = "512m"
  cpu_limit = "0.5"
  
  # Configurações de rede
  network_name = "dev_network"
  subnet_cidr = "172.30.1.0/24"
  
  # Variáveis de ambiente específicas do dev
  app_env_vars = {
    NODE_ENV = "development"
    DEBUG = "true"
    LOG_LEVEL = "debug"
    DATABASE_URL = "postgresql://dev_user:dev_pass@dev_db:5432/dev_db"
  }
}

# Módulo para ambiente de staging
module "staging_environment" {
  source = "./modules/environment"
  
  environment = "staging"
  instance_size = "medium"
  instance_count = 2
  memory_limit = "1g"
  cpu_limit = "1.0"
  
  # Configurações de rede
  network_name = "staging_network"
  subnet_cidr = "172.30.2.0/24"
  
  # Variáveis de ambiente específicas do staging
  app_env_vars = {
    NODE_ENV = "staging"
    DEBUG = "false"
    LOG_LEVEL = "info"
    DATABASE_URL = "postgresql://staging_user:staging_pass@staging_db:5432/staging_db"
  }
}

# Módulo para ambiente de produção
module "prod_environment" {
  source = "./modules/environment"
  
  environment = "prod"
  instance_size = "large"
  instance_count = 3
  memory_limit = "2g"
  cpu_limit = "2.0"
  
  # Configurações de rede
  network_name = "prod_network"
  subnet_cidr = "172.30.3.0/24"
  
  # Variáveis de ambiente específicas do prod
  app_env_vars = {
    NODE_ENV = "production"
    DEBUG = "false"
    LOG_LEVEL = "warn"
    DATABASE_URL = "postgresql://prod_user:prod_pass@prod_db:5432/prod_db"
  }
}

# Load Balancer para distribuir tráfego entre ambientes
resource "docker_container" "nginx_lb" {
  name  = "nginx-load-balancer"
  image = "nginx:alpine"
  
  ports {
    internal = 80
    external = 8081
  }
  
  volumes {
    host_path      = "/home/leandro/Projetos/Rocketseat/Docker/Terraform/nginx/nginx.conf"
    container_path = "/etc/nginx/nginx.conf"
  }
  
  # Conectar às redes dos ambientes
  networks_advanced {
    name = module.dev_environment.network.name
  }
  
  networks_advanced {
    name = module.staging_environment.network.name
  }
  
  networks_advanced {
    name = module.prod_environment.network.name
  }
  
  depends_on = [
    module.dev_environment,
    module.staging_environment,
    module.prod_environment
  ]
}

# Rede principal removida - cada ambiente tem sua própria rede
