# Configurações específicas do ambiente de staging
environment = "staging"
instance_size = "medium"
instance_count = 2
memory_limit = "1g"
cpu_limit = "1.0"

# Configurações de rede
network_name = "staging_network"
subnet_cidr = "172.20.2.0/24"

# Variáveis de ambiente da aplicação
app_env_vars = {
  NODE_ENV = "staging"
  DEBUG = "false"
  LOG_LEVEL = "info"
  DATABASE_URL = "postgresql://staging_user:staging_pass@staging_db:5432/staging_db"
  API_URL = "http://staging.localhost/api"
  REDIS_URL = "redis://staging_redis:6379"
}
