variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region (e.g., eastus, westeurope)"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for private endpoint"
  type        = string
}

# ============================================
# CREDENTIALS (SENSITIVE!)
# ============================================

variable "sql_admin_username" {
  description = "SQL Server administrator username"
  type        = string
  sensitive   = true
}

variable "sql_admin_password" {
  description = "SQL Server administrator password"
  type        = string
  sensitive   = true
}


variable "database_name" {
  description = "Name of the SQL database"
  type        = string
}

variable "sku_name" {
  description = "Database SKU (performance tier)"
  type        = string
}

variable "max_size_gb" {
  description = "Maximum database size in gigabytes"
  type        = number
}

variable "backup_retention_days" {
  description = "Number of days to retain automated backups"
  type        = number
  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "Backup retention must be between 7 and 35 days (Azure limits)."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backups (copy to paired region)"
  type        = bool
  default = false
}

# ============================================
# TAGS
# ============================================

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# ============================================
# OPTIONAL VARIABLES (WITH DEFAULTS)
# ============================================

variable "enable_auditing" {
  description = "Enable database auditing"
  type        = bool
  default     = true
}

variable "enable_threat_detection" {
  description = "Enable advanced threat detection"
  type        = bool
  default     = false
}
