# Exemplo de Uso - Rocketseat Docker Challenge

## 🚀 Deploy Rápido

### 1. Preparação
```bash
# Navegar para o diretório do Terraform
cd /home/leandro/Projetos/Rocketseat/Docker/Terraform

# Verificar se o Docker está rodando
docker ps
```

### 2. Deploy de Todos os Ambientes
```bash
# Deploy completo
./scripts/deploy.sh all

# Ou deploy manual
terraform init
terraform plan
terraform apply
```

### 3. Verificar Status
```bash
# Ver containers rodando
./scripts/deploy.sh status

# Ver informações dos ambientes
./scripts/deploy.sh info
```

## 🌐 Testando os Ambientes

### Acessar Load Balancer Principal
```bash
curl http://localhost:8080
```

### Testar Ambientes Específicos
```bash
# Development
curl http://dev.localhost

# Staging  
curl http://staging.localhost

# Production
curl http://prod.localhost
```

### Verificar Bancos de Dados
```bash
# Dev
docker exec -it dev_database psql -U dev_user -d dev_db

# Staging
docker exec -it staging_database psql -U staging_user -d staging_db

# Prod
docker exec -it prod_database psql -U prod_user -d prod_db
```

## 📊 Monitoramento

### Prometheus
```bash
# Staging
open http://localhost:9091

# Production
open http://localhost:9092
```

### Logs dos Containers
```bash
# Ver logs de um container específico
docker logs dev_app_1
docker logs staging_app_1
docker logs prod_app_1

# Ver logs em tempo real
docker logs -f dev_app_1
```

## 🔧 Comandos Úteis

### Gerenciar Containers
```bash
# Listar todos os containers
docker ps -a

# Parar todos os containers do projeto
docker stop $(docker ps -q --filter "name=dev_")
docker stop $(docker ps -q --filter "name=staging_")
docker stop $(docker ps -q --filter "name=prod_")

# Remover containers parados
docker container prune
```

### Gerenciar Volumes
```bash
# Listar volumes
docker volume ls

# Remover volumes não utilizados
docker volume prune
```

### Gerenciar Redes
```bash
# Listar redes
docker network ls

# Inspecionar rede específica
docker network inspect dev_network
docker network inspect staging_network
docker network inspect prod_network
```

## 🧪 Testes de Carga

### Usando curl para simular tráfego
```bash
# Teste básico
for i in {1..10}; do curl -s http://localhost:8080 > /dev/null; done

# Teste com diferentes ambientes
for i in {1..5}; do curl -s http://dev.localhost > /dev/null; done
for i in {1..5}; do curl -s http://staging.localhost > /dev/null; done
for i in {1..5}; do curl -s http://prod.localhost > /dev/null; done
```

### Usando Apache Bench (se instalado)
```bash
# Teste de carga no load balancer
ab -n 100 -c 10 http://localhost:8080/

# Teste específico por ambiente
ab -n 50 -c 5 http://dev.localhost/
ab -n 50 -c 5 http://staging.localhost/
ab -n 50 -c 5 http://prod.localhost/
```

## 🔍 Troubleshooting

### Container não inicia
```bash
# Ver logs de erro
docker logs <container_name>

# Verificar configuração
docker inspect <container_name>

# Reiniciar container
docker restart <container_name>
```

### Porta já em uso
```bash
# Verificar qual processo está usando a porta
sudo netstat -tulpn | grep :8080
sudo lsof -i :8080

# Matar processo se necessário
sudo kill -9 <PID>
```

### Problemas de rede
```bash
# Verificar conectividade entre containers
docker exec -it dev_app_1 ping staging_app_1
docker exec -it dev_app_1 ping prod_app_1

# Verificar DNS interno
docker exec -it dev_app_1 nslookup staging_app_1
```

## 🧹 Limpeza Completa

### Remover Tudo
```bash
# Parar e remover todos os containers
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)

# Remover todas as redes
docker network prune -f

# Remover todos os volumes
docker volume prune -f

# Destruir infraestrutura Terraform
terraform destroy -auto-approve
```

### Limpeza Seletiva
```bash
# Remover apenas ambiente de dev
docker stop $(docker ps -q --filter "name=dev_")
docker rm $(docker ps -q --filter "name=dev_")
docker network rm dev_network

# Remover apenas staging
docker stop $(docker ps -q --filter "name=staging_")
docker rm $(docker ps -q --filter "name=staging_")
docker network rm staging_network
```

## 📈 Monitoramento Avançado

### Verificar Uso de Recursos
```bash
# Estatísticas de containers
docker stats

# Estatísticas de um container específico
docker stats dev_app_1

# Uso de disco
docker system df
```

### Health Checks
```bash
# Verificar saúde dos containers
docker inspect dev_app_1 | grep -A 5 "Health"

# Health check manual
curl -f http://localhost:3001/health || echo "App não está saudável"
```

## 🎯 Próximos Passos

1. **Configurar CI/CD**: Integrar com GitHub Actions ou GitLab CI
2. **Adicionar Métricas**: Implementar Grafana para dashboards
3. **Backup**: Configurar backup automático dos bancos de dados
4. **Segurança**: Implementar secrets management
5. **Scaling**: Adicionar auto-scaling baseado em métricas
