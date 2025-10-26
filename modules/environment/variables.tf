# Variáveis do módulo de ambiente

variable "environment" {
  description = "Nome do ambiente (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "instance_size" {
  description = "Tamanho da instância (small, medium, large)"
  type        = string
  default     = "small"
}

variable "instance_count" {
  description = "Número de instâncias da aplicação"
  type        = number
  default     = 1
}

variable "memory_limit" {
  description = "Limite de memória para os containers"
  type        = string
  default     = "512m"
}

variable "cpu_limit" {
  description = "Limite de CPU para os containers"
  type        = string
  default     = "0.5"
}

variable "network_name" {
  description = "Nome da rede Docker"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR da subnet para o ambiente"
  type        = string
}

variable "app_env_vars" {
  description = "Variáveis de ambiente para a aplicação"
  type        = map(string)
  default     = {}
}
