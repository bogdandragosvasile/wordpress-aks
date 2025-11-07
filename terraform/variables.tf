variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-wordpress-aks"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "aks_cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-wordpress"
}

variable "aks_node_count" {
  description = "Number of nodes in the default node pool"
  type        = number
  default     = 3
}

variable "aks_vm_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "aks_enable_auto_scaling" {
  description = "Enable auto-scaling for AKS node pool"
  type        = bool
  default     = true
}

variable "aks_min_count" {
  description = "Minimum node count for auto-scaling"
  type        = number
  default     = 3
}

variable "aks_max_count" {
  description = "Maximum node count for auto-scaling"
  type        = number
  default     = 10
}

variable "mysql_server_name" {
  description = "Name of the MySQL server"
  type        = string
}

variable "mysql_admin_login" {
  description = "MySQL administrator login"
  type        = string
  sensitive   = true
}

variable "mysql_admin_password" {
  description = "MySQL administrator password"
  type        = string
  sensitive   = true
}

variable "mysql_version" {
  description = "MySQL version"
  type        = string
  default     = "8.0"
}

variable "mysql_sku_name" {
  description = "MySQL SKU name"
  type        = string
  default     = "GP_Gen5_2"
}

variable "mysql_storage_mb" {
  description = "MySQL storage in MB"
  type        = number
  default     = 51200
}

variable "key_vault_name" {
  description = "Name of the Key Vault"
  type        = string
}

variable "acr_name" {
  description = "Name of the Azure Container Registry"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "production"
    ManagedBy   = "Terraform"
    Application = "WordPress"
  }
}

variable "enable_monitoring" {
  description = "Enable Azure Monitor"
  type        = bool
  default     = true
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "law-wordpress"
}

variable "enable_network_policy" {
  description = "Enable Kubernetes network policy"
  type        = bool
  default     = true
}

variable "network_plugin" {
  description = "Network plugin for AKS (azure or kubenet)"
  type        = string
  default     = "azure"
}

variable "dns_prefix" {
  description = "DNS prefix for AKS cluster"
  type        = string
  default     = "wordpress"
}

variable "wordpress_domain" {
  description = "Domain name for WordPress site"
  type        = string
  default     = ""
}

variable "enable_ingress_ssl" {
  description = "Enable SSL/TLS for ingress"
  type        = bool
  default     = true
}

variable "cert_manager_email" {
  description = "Email for cert-manager certificate requests"
  type        = string
  default     = "admin@example.com"
}

