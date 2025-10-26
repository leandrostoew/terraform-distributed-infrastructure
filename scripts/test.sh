#!/bin/bash

# Script para testar a infraestrutura
# Uso: ./test.sh [dev|staging|prod|all]

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para imprimir mensagens coloridas
print_message() {
    echo -e "${BLUE}[TEST]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[FAIL]${NC} $1"
}

# Contador de testes
TESTS_PASSED=0
TESTS_FAILED=0

# Função para executar teste
run_test() {
    local test_name="$1"
    local test_command="$2"
    
    print_message "Executando: $test_name"
    
    if eval "$test_command" > /dev/null 2>&1; then
        print_success "$test_name"
        ((TESTS_PASSED++))
        return 0
    else
        print_error "$test_name"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Teste de conectividade HTTP
test_http_connectivity() {
    local url="$1"
    local expected_status="${2:-200}"
    
    local status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url" || echo "000")
    
    if [ "$status_code" = "$expected_status" ]; then
        print_success "HTTP $url - Status: $status_code"
        ((TESTS_PASSED++))
    else
        print_error "HTTP $url - Status: $status_code (esperado: $expected_status)"
        ((TESTS_FAILED++))
    fi
}

# Teste de container
test_container() {
    local container_name="$1"
    
    if docker ps --format "{{.Names}}" | grep -q "^${container_name}$"; then
        print_success "Container $container_name está rodando"
        ((TESTS_PASSED++))
    else
        print_error "Container $container_name não está rodando"
        ((TESTS_FAILED++))
    fi
}

# Teste de rede
test_network() {
    local network_name="$1"
    
    if docker network ls --format "{{.Name}}" | grep -q "^${network_name}$"; then
        print_success "Rede $network_name existe"
        ((TESTS_PASSED++))
    else
        print_error "Rede $network_name não existe"
        ((TESTS_FAILED++))
    fi
}

# Teste de porta
test_port() {
    local port="$1"
    
    if netstat -tuln 2>/dev/null | grep -q ":$port "; then
        print_success "Porta $port está em uso"
        ((TESTS_PASSED++))
    else
        print_error "Porta $port não está em uso"
        ((TESTS_FAILED++))
    fi
}

# Teste de banco de dados
test_database() {
    local container_name="$1"
    local db_name="$2"
    local user="$3"
    
    if docker exec "$container_name" psql -U "$user" -d "$db_name" -c "SELECT 1;" > /dev/null 2>&1; then
        print_success "Banco de dados $db_name acessível"
        ((TESTS_PASSED++))
    else
        print_error "Banco de dados $db_name não acessível"
        ((TESTS_FAILED++))
    fi
}

# Testes do ambiente de desenvolvimento
test_dev_environment() {
    print_message "Testando ambiente de desenvolvimento..."
    
    test_container "dev_app_1"
    test_container "dev_database"
    test_network "dev_network"
    test_port "3001"
    test_port "5432"
    test_http_connectivity "http://localhost:3001"
    test_database "dev_database" "dev_db" "dev_user"
}

# Testes do ambiente de staging
test_staging_environment() {
    print_message "Testando ambiente de staging..."
    
    test_container "staging_app_1"
    test_container "staging_app_2"
    test_container "staging_database"
    test_container "staging_monitoring"
    test_network "staging_network"
    test_port "3011"
    test_port "3012"
    test_port "5433"
    test_port "9091"
    test_http_connectivity "http://localhost:3011"
    test_http_connectivity "http://localhost:3012"
    test_http_connectivity "http://localhost:9091"
    test_database "staging_database" "staging_db" "staging_user"
}

# Testes do ambiente de produção
test_prod_environment() {
    print_message "Testando ambiente de produção..."
    
    test_container "prod_app_1"
    test_container "prod_app_2"
    test_container "prod_app_3"
    test_container "prod_database"
    test_container "prod_monitoring"
    test_container "prod_logging"
    test_network "prod_network"
    test_port "3021"
    test_port "3022"
    test_port "3023"
    test_port "5434"
    test_port "9092"
    test_port "5044"
    test_http_connectivity "http://localhost:3021"
    test_http_connectivity "http://localhost:3022"
    test_http_connectivity "http://localhost:3023"
    test_http_connectivity "http://localhost:9092"
    test_database "prod_database" "prod_db" "prod_user"
}

# Testes do load balancer
test_load_balancer() {
    print_message "Testando load balancer..."
    
    test_container "nginx-load-balancer"
    test_port "8080"
    test_http_connectivity "http://localhost:8080"
    test_http_connectivity "http://dev.localhost" "200"
    test_http_connectivity "http://staging.localhost" "200"
    test_http_connectivity "http://prod.localhost" "200"
}

# Teste de conectividade entre containers
test_container_connectivity() {
    print_message "Testando conectividade entre containers..."
    
    # Teste de conectividade entre apps e banco no mesmo ambiente
    if docker exec dev_app_1 ping -c 1 dev_database > /dev/null 2>&1; then
        print_success "Conectividade dev_app_1 -> dev_database"
        ((TESTS_PASSED++))
    else
        print_error "Conectividade dev_app_1 -> dev_database"
        ((TESTS_FAILED++))
    fi
    
    if docker exec staging_app_1 ping -c 1 staging_database > /dev/null 2>&1; then
        print_success "Conectividade staging_app_1 -> staging_database"
        ((TESTS_PASSED++))
    else
        print_error "Conectividade staging_app_1 -> staging_database"
        ((TESTS_FAILED++))
    fi
    
    if docker exec prod_app_1 ping -c 1 prod_database > /dev/null 2>&1; then
        print_success "Conectividade prod_app_1 -> prod_database"
        ((TESTS_PASSED++))
    else
        print_error "Conectividade prod_app_1 -> prod_database"
        ((TESTS_FAILED++))
    fi
}

# Teste de recursos do sistema
test_system_resources() {
    print_message "Testando recursos do sistema..."
    
    # Verificar uso de memória
    local memory_usage=$(docker stats --no-stream --format "table {{.MemUsage}}" | grep -v "MEM USAGE" | head -1 | cut -d'/' -f1 | tr -d ' ')
    if [ -n "$memory_usage" ]; then
        print_success "Uso de memória: $memory_usage"
        ((TESTS_PASSED++))
    else
        print_warning "Não foi possível verificar uso de memória"
    fi
    
    # Verificar número de containers
    local container_count=$(docker ps --format "{{.Names}}" | wc -l)
    print_success "Containers rodando: $container_count"
    ((TESTS_PASSED++))
}

# Função principal
main() {
    print_message "Iniciando testes da infraestrutura..."
    echo "=========================================="
    
    case "${1:-all}" in
        "dev")
            test_dev_environment
            ;;
        "staging")
            test_staging_environment
            ;;
        "prod")
            test_prod_environment
            ;;
        "all")
            test_load_balancer
            test_dev_environment
            test_staging_environment
            test_prod_environment
            test_container_connectivity
            test_system_resources
            ;;
        *)
            echo "Uso: $0 [dev|staging|prod|all]"
            exit 1
            ;;
    esac
    
    echo "=========================================="
    print_message "Resumo dos testes:"
    print_success "Testes aprovados: $TESTS_PASSED"
    if [ $TESTS_FAILED -gt 0 ]; then
        print_error "Testes falharam: $TESTS_FAILED"
    else
        print_success "Testes falharam: $TESTS_FAILED"
    fi
    
    local total_tests=$((TESTS_PASSED + TESTS_FAILED))
    if [ $total_tests -gt 0 ]; then
        local success_rate=$((TESTS_PASSED * 100 / total_tests))
        print_message "Taxa de sucesso: $success_rate%"
    fi
    
    if [ $TESTS_FAILED -eq 0 ]; then
        print_success "Todos os testes passaram! 🎉"
        exit 0
    else
        print_error "Alguns testes falharam. Verifique a infraestrutura."
        exit 1
    fi
}

# Executar função principal
main "$@"
