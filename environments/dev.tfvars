# Configurações específicas do ambiente de desenvolvimento
environment = "dev"
instance_size = "small"
instance_count = 1
memory_limit = "512m"
cpu_limit = "0.5"

# Configurações de rede
network_name = "dev_network"
subnet_cidr = "172.20.1.0/24"

# Variáveis de ambiente da aplicação
app_env_vars = {
  NODE_ENV = "development"
  DEBUG = "true"
  LOG_LEVEL = "debug"
  DATABASE_URL = "postgresql://dev_user:dev_pass@dev_db:5432/dev_db"
  API_URL = "http://dev.localhost/api"
  REDIS_URL = "redis://dev_redis:6379"
}
