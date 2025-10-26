# Configurações específicas do ambiente de produção
environment = "prod"
instance_size = "large"
instance_count = 3
memory_limit = "2g"
cpu_limit = "2.0"

# Configurações de rede
network_name = "prod_network"
subnet_cidr = "172.20.3.0/24"

# Variáveis de ambiente da aplicação
app_env_vars = {
  NODE_ENV = "production"
  DEBUG = "false"
  LOG_LEVEL = "warn"
  DATABASE_URL = "postgresql://prod_user:prod_pass@prod_db:5432/prod_db"
  API_URL = "http://prod.localhost/api"
  REDIS_URL = "redis://prod_redis:6379"
}
