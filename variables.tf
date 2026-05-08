variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  
  # Only allow these values
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "Address space for the Virtual Network (VNet)"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "database_subnet_prefix" {
  description = "Address prefix for the database subnet"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "allowed_ip_ranges" {
  description = "IP ranges allowed to access the database (for management)"
  type        = list(string)
  default     = []
}

variable "sql_admin_username" {
  description = "SQL Server administrator username"
  type        = string
  sensitive   = true  # Hides from logs
  validation {
    condition     = !contains(["admin", "administrator", "root", "sa"], lower(var.sql_admin_username))
    error_message = "Username cannot be a reserved name."
  }
}

variable "sql_admin_password" {
  description = "SQL Server administrator password"
  type        = string
  sensitive   = true  # Hides from logs
  validation {
    condition     = length(var.sql_admin_password) >= 8
    error_message = "Password must be at least 8 characters long."
  }
}


# ============================================
# DATABASE CONFIGURATION
# ============================================

variable "database_name" {
  description = "Name of the SQL database"
  type        = string
  default     = "appdb"
}

variable "database_sku" {
  description = "Database SKU (size/performance tier)"
  type        = string
  default     = "S0"  
}

variable "database_max_size_gb" {
  description = "Maximum size of the database in GB"
  type        = number
  default     = 10
  validation {
    condition     = var.database_max_size_gb >= 1 && var.database_max_size_gb <= 4096
    error_message = "Database size must be between 1 and 4096 GB."
  }
}

# ============================================
# BACKUP CONFIGURATION
# ============================================

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default = 7
  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "Backup retention must be between 7 and 35 days."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backups (copies to another region)"
  type        = bool
  default     = false
}
