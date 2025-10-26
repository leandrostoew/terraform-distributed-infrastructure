# Arquitetura da Infraestrutura

## Diagrama de Alto Nível

```
┌─────────────────────────────────────────────────────────────────┐
│                        Load Balancer                           │
│                    (Nginx - Port 8080)                        │
└─────────────────────┬───────────────────────────────────────────┘
                      │
        ┌─────────────┼─────────────┐
        │             │             │
        ▼             ▼             ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│    DEV      │ │  STAGING    │ │    PROD     │
│ Environment │ │ Environment │ │ Environment │
└─────────────┘ └─────────────┘ └─────────────┘
```

## Detalhamento por Ambiente

### Development Environment
```
┌─────────────────────────────────────────┐
│            DEV Network                   │
│         (172.20.1.0/24)                 │
├─────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────────┐   │
│  │   App 1     │  │   Database      │   │
│  │ (Node.js)   │  │  (PostgreSQL)   │   │
│  │ Port: 3001  │  │  Port: 5432     │   │
│  │ 512m RAM    │  │  15-alpine      │   │
│  │ 0.5 CPU     │  │                 │   │
│  └─────────────┘  └─────────────────┘   │
└─────────────────────────────────────────┘
```

### Staging Environment
```
┌─────────────────────────────────────────────────────────┐
│                STAGING Network                         │
│                 (172.20.2.0/24)                        │
├─────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐ │
│  │   App 1     │  │   App 2     │  │   Database      │ │
│  │ (Node.js)   │  │ (Node.js)   │  │  (PostgreSQL)   │ │
│  │ Port: 3011  │  │ Port: 3012  │  │  Port: 5433     │ │
│  │ 1g RAM      │  │ 1g RAM      │  │  15-alpine      │ │
│  │ 1.0 CPU     │  │ 1.0 CPU     │  │                 │ │
│  └─────────────┘  └─────────────┘  └─────────────────┘ │
│  ┌─────────────────────────────────────────────────────┐ │
│  │              Prometheus                            │ │
│  │            (Monitoring)                            │ │
│  │            Port: 9091                              │ │
│  └─────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
```

### Production Environment
```
┌─────────────────────────────────────────────────────────────────┐
│                    PROD Network                                 │
│                     (172.20.3.0/24)                            │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────┐ │
│  │   App 1     │  │   App 2     │  │   App 3     │  │Database │ │
│  │ (Node.js)   │  │ (Node.js)   │  │ (Node.js)   │  │(Postgre)│ │
│  │ Port: 3021  │  │ Port: 3022  │  │ Port: 3023  │  │Port:5434│ │
│  │ 2g RAM      │  │ 2g RAM      │  │ 2g RAM      │  │15-alpine│ │
│  │ 2.0 CPU     │  │ 2.0 CPU     │  │ 2.0 CPU     │  │         │ │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────┘ │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                    Prometheus                              │ │
│  │                  (Monitoring)                              │ │
│  │                  Port: 9092                                │ │
│  └─────────────────────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                    Logstash                                │ │
│  │                   (Logging)                                │ │
│  │                   Port: 5044                               │ │
│  └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

## Fluxo de Tráfego

```
Internet Request
       │
       ▼
┌─────────────────┐
│  Load Balancer  │ ──► Route based on Host header
│   (Nginx)       │     - dev.localhost → DEV
│  Port: 8080     │     - staging.localhost → STAGING
└─────────────────┘     - prod.localhost → PROD
       │
       ▼
┌─────────────────┐
│  Environment    │ ──► Load balance between app instances
│   Selection     │     - DEV: 1 instance
│                 │     - STAGING: 2 instances
└─────────────────┘     - PROD: 3 instances
       │
       ▼
┌─────────────────┐
│  Application    │ ──► Node.js containers with http-server
│   Instances     │     - Health checks enabled
└─────────────────┘     - Auto-restart on failure
       │
       ▼
┌─────────────────┐
│   Database      │ ──► PostgreSQL containers
│   Connection    │     - Isolated per environment
└─────────────────┘     - Persistent data volumes
```

## Configurações de Rede

### Subnets por Ambiente
- **DEV**: `172.20.1.0/24` (254 hosts)
- **STAGING**: `172.20.2.0/24` (254 hosts)  
- **PROD**: `172.20.3.0/24` (254 hosts)

### Portas Expostas
- **Load Balancer**: 8080
- **DEV App**: 3001
- **STAGING App**: 3011-3012
- **PROD App**: 3021-3023
- **DEV DB**: 5432
- **STAGING DB**: 5433
- **PROD DB**: 5434
- **STAGING Prometheus**: 9091
- **PROD Prometheus**: 9092
- **PROD Logstash**: 5044

## Recursos por Ambiente

### Development
- **Instâncias**: 1x small
- **RAM**: 512m
- **CPU**: 0.5 cores
- **Monitoramento**: Não
- **Logging**: Básico

### Staging
- **Instâncias**: 2x medium
- **RAM**: 1g cada
- **CPU**: 1.0 cores cada
- **Monitoramento**: Prometheus
- **Logging**: Básico

### Production
- **Instâncias**: 3x large
- **RAM**: 2g cada
- **CPU**: 2.0 cores cada
- **Monitoramento**: Prometheus
- **Logging**: Logstash + Prometheus

## Persistência de Dados

### Volumes Docker
- **Database Data**: `/modules/environment/data/{env}/`
- **Application Logs**: Container logs
- **Monitoring Data**: Prometheus data directory

### Backup Strategy
- **Database**: Volume snapshots
- **Configuration**: Terraform state files
- **Logs**: Centralized logging (prod only)

## Segurança

### Network Isolation
- Cada ambiente em rede separada
- Comunicação controlada via load balancer
- Sem acesso direto entre ambientes

### Access Control
- Containers com usuários não-root
- Volumes com permissões restritivas
- Logs de acesso via Prometheus

### Secrets Management
- Variáveis de ambiente por ambiente
- Senhas de banco isoladas
- Configurações via Terraform variables
