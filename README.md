# Rocketseat Docker Challenge - Infrastructure as Code

Este projeto implementa uma infraestrutura distribuída em três ambientes (dev, staging e prod) usando Terraform e Docker, demonstrando conceitos de Infrastructure as Code (IaC).

## 🏗️ Arquitetura

### Ambientes

- **Development (dev)**: 1 instância pequena, configurações de debug habilitadas
- **Staging**: 2 instâncias médias, configurações de teste
- **Production (prod)**: 3 instâncias grandes, configurações otimizadas

### Componentes por Ambiente

- **Aplicação**: Containers Node.js com http-server
- **Banco de Dados**: PostgreSQL 15
- **Monitoramento**: Prometheus (staging e prod)
- **Logging**: Elastic Logstash (apenas prod)
- **Load Balancer**: Nginx distribuindo tráfego entre ambientes

### Redes

Cada ambiente possui sua própria rede Docker:
- Dev: `172.20.1.0/24`
- Staging: `172.20.2.0/24`
- Production: `172.20.3.0/24`

## 📁 Estrutura do Projeto

```
Terraform/
├── main.tf                          # Configuração principal
├── variables.tf                     # Variáveis globais
├── outputs.tf                       # Outputs da infraestrutura
├── terraform.tf                     # Configuração do Terraform
├── environments/                    # Configurações por ambiente
│   ├── dev.tfvars
│   ├── staging.tfvars
│   └── prod.tfvars
├── modules/
│   └── environment/                 # Módulo reutilizável
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── monitoring/
│           └── prometheus.yml
├── nginx/
│   └── nginx.conf                   # Configuração do load balancer
└── scripts/
    └── deploy.sh                    # Script de deploy
```

## 🚀 Como Usar

### Pré-requisitos

- Docker instalado e rodando
- Terraform >= 1.0 instalado
- Acesso ao Docker daemon

### Deploy Rápido

```bash
# Deploy de todos os ambientes
./scripts/deploy.sh all

# Deploy de ambiente específico
./scripts/deploy.sh dev
./scripts/deploy.sh staging
./scripts/deploy.sh prod
```

### Deploy Manual

```bash
# Inicializar Terraform
terraform init

# Verificar plano de execução
terraform plan

# Aplicar configurações
terraform apply

# Ver outputs
terraform output
```

### Comandos Úteis

```bash
# Ver status dos containers
./scripts/deploy.sh status

# Ver informações dos ambientes
./scripts/deploy.sh info

# Destruir infraestrutura
./scripts/deploy.sh cleanup
```

## 🌐 Acessos

Após o deploy, os serviços estarão disponíveis em:

### Load Balancer Principal
- **URL**: http://localhost:8080
- **Descrição**: Ponto de entrada principal com informações dos ambientes

### Ambientes Específicos
- **Dev**: http://dev.localhost (portas 3001-3002)
- **Staging**: http://staging.localhost (portas 3011-3012)
- **Production**: http://prod.localhost (portas 3021-3023)

### Bancos de Dados
- **Dev**: localhost:5432
- **Staging**: localhost:5433
- **Production**: localhost:5434

### Monitoramento
- **Staging Prometheus**: http://localhost:9091
- **Production Prometheus**: http://localhost:9092

## 🔧 Configurações por Ambiente

### Development
- **Instâncias**: 1x small (512m RAM, 0.5 CPU)
- **Debug**: Habilitado
- **Log Level**: Debug
- **Monitoramento**: Não

### Staging
- **Instâncias**: 2x medium (1g RAM, 1.0 CPU)
- **Debug**: Desabilitado
- **Log Level**: Info
- **Monitoramento**: Prometheus

### Production
- **Instâncias**: 3x large (2g RAM, 2.0 CPU)
- **Debug**: Desabilitado
- **Log Level**: Warn
- **Monitoramento**: Prometheus + Logstash

## 📊 Monitoramento

### Prometheus
- Coleta métricas de aplicação, banco de dados e nginx
- Configuração específica por ambiente
- Dashboards disponíveis nas portas 9091 (staging) e 9092 (prod)

### Logs
- Logstash configurado apenas em produção
- Coleta logs de todos os containers do ambiente
- Disponível na porta 5044

## 🛠️ Customização

### Adicionar Novo Ambiente

1. Criar arquivo `environments/novo_ambiente.tfvars`
2. Adicionar configuração no `main.tf`
3. Executar `terraform plan` e `terraform apply`

### Modificar Recursos

1. Editar arquivos `.tf` correspondentes
2. Executar `terraform plan` para verificar mudanças
3. Executar `terraform apply` para aplicar

### Variáveis de Ambiente

As variáveis são configuradas em `environments/*.tfvars` e incluem:
- Configurações de rede
- Tamanhos de instância
- Variáveis da aplicação
- Configurações de banco de dados

## 🧹 Limpeza

Para remover toda a infraestrutura:

```bash
# Usando script
./scripts/deploy.sh cleanup

# Ou manualmente
terraform destroy
```

## 📝 Notas Importantes

- Este projeto usa Docker local, não requer cloud provider
- Os dados são persistidos em volumes Docker
- O estado do Terraform é salvo localmente em `terraform.tfstate`
- Para produção real, considere usar backend remoto (S3, GCS, etc.)

## 🔍 Troubleshooting

### Docker não está rodando
```bash
sudo systemctl start docker
# ou
sudo service docker start
```

### Porta já em uso
Verifique se as portas estão livres:
```bash
netstat -tulpn | grep :8080
```

### Containers não iniciam
Verifique logs:
```bash
docker logs <container_name>
```

### Terraform state lock
```bash
terraform force-unlock <lock_id>
```
