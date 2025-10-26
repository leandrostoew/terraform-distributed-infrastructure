#!/bin/bash

# Script para deploy da infraestrutura com Terraform
# Uso: ./deploy.sh [dev|staging|prod|all]

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para imprimir mensagens coloridas
print_message() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar se o Docker está rodando
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker não está rodando. Por favor, inicie o Docker e tente novamente."
        exit 1
    fi
    print_success "Docker está rodando"
}

# Inicializar Terraform
init_terraform() {
    print_message "Inicializando Terraform..."
    terraform init
    print_success "Terraform inicializado"
}

# Deploy de um ambiente específico
deploy_environment() {
    local env=$1
    print_message "Fazendo deploy do ambiente: $env"
    
    # Verificar se o arquivo de variáveis existe
    if [ ! -f "environments/${env}.tfvars" ]; then
        print_error "Arquivo de variáveis environments/${env}.tfvars não encontrado"
        exit 1
    fi
    
    # Plan
    print_message "Executando terraform plan para $env..."
    terraform plan -var-file="environments/${env}.tfvars" -out="${env}.tfplan"
    
    # Apply
    print_message "Executando terraform apply para $env..."
    terraform apply "${env}.tfplan"
    
    print_success "Ambiente $env deployado com sucesso!"
}

# Deploy de todos os ambientes
deploy_all() {
    print_message "Fazendo deploy de todos os ambientes..."
    terraform plan -out="all.tfplan"
    terraform apply "all.tfplan"
    print_success "Todos os ambientes deployados com sucesso!"
}

# Mostrar status dos containers
show_status() {
    print_message "Status dos containers:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# Mostrar informações dos ambientes
show_info() {
    print_message "Informações dos ambientes:"
    terraform output
}

# Limpar recursos
cleanup() {
    print_warning "Isso irá destruir todos os recursos. Tem certeza? (y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        print_message "Destruindo recursos..."
        terraform destroy -auto-approve
        print_success "Recursos destruídos"
    else
        print_message "Operação cancelada"
    fi
}

# Função principal
main() {
    case "${1:-all}" in
        "dev"|"staging"|"prod")
            check_docker
            init_terraform
            deploy_environment "$1"
            show_status
            show_info
            ;;
        "all")
            check_docker
            init_terraform
            deploy_all
            show_status
            show_info
            ;;
        "status")
            show_status
            ;;
        "info")
            show_info
            ;;
        "cleanup")
            cleanup
            ;;
        *)
            echo "Uso: $0 [dev|staging|prod|all|status|info|cleanup]"
            echo ""
            echo "Comandos disponíveis:"
            echo "  dev       - Deploy apenas do ambiente de desenvolvimento"
            echo "  staging   - Deploy apenas do ambiente de staging"
            echo "  prod      - Deploy apenas do ambiente de produção"
            echo "  all       - Deploy de todos os ambientes (padrão)"
            echo "  status    - Mostrar status dos containers"
            echo "  info      - Mostrar informações dos ambientes"
            echo "  cleanup   - Destruir todos os recursos"
            exit 1
            ;;
    esac
}

# Executar função principal
main "$@"
