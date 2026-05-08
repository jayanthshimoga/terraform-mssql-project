terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"  # Official Azure provider
      version = "~> 3.0"              # Use any 3.x version
    }
  }
}

provider "azurerm" {
  features {
    # Enable deletion protection features
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    
    key_vault {
      purge_soft_delete_on_destroy = true
      recover_soft_deleted_key_vaults = true
    }
  }
}


locals {
  # Common tags applied to ALL resources
  # Tags help organize and track resources
  common_tags = {
    Environment = var.environment
    Project     = "MSSQL-Private"
    ManagedBy   = "Terraform"
    CreatedBy   = "DevOps"
    CostCenter  = "IT"
  }
  
  # Naming convention: prefix-purpose-environment-suffix
  # Example: rg-mssql-dev-001
  resource_prefix = "mssql-${var.environment}"
}

# Container for all Azure resources
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.resource_prefix}"
  location = var.location
  tags     = local.common_tags
}

# ============================================
# MODULE: NETWORKING
# ============================================
# Creates the VNet and Subnets (the network infrastructure)
# 
# WHY SEPARATE MODULE?
# - Network is complex and reusable
# - Can be used for other projects too
# - Keeps this file clean

module "networking" {
  source = "./modules/networking"
  
  # Pass required information to the module
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment
  
  # Network configuration
  vnet_address_space     = var.vnet_address_space
  database_subnet_prefix = var.database_subnet_prefix
  
  # Tags
  tags = local.common_tags
}

# ============================================
# MODULE: SECURITY (Network Security Group)
# ============================================
# Creates firewall rules for the database subnet
#
# WHAT IT DOES:
# - Blocks internet access
# - Allows traffic only from specific sources
# - Protects the database

module "security" {
  source = "./modules/security"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment
  
  # Link to the database subnet
  subnet_id = module.networking.database_subnet_id
  
  # Security rules
  allowed_ip_ranges = var.allowed_ip_ranges
  
  tags = local.common_tags
}

# ============================================
# MODULE: DATABASE (Azure SQL Server)
# ============================================
# Creates the actual SQL Server and Database
# in the private subnet (no public access!)

module "database" {
  source = "./modules/database"
  
  # WHERE to create it
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  environment         = var.environment
  
  # NETWORK configuration (private!)
  subnet_id = module.networking.database_subnet_id
  
  # CREDENTIALS (from pipeline variables)
  sql_admin_username = var.sql_admin_username
  sql_admin_password = var.sql_admin_password
  
  # DATABASE specifications
  database_name   = var.database_name
  sku_name        = var.database_sku
  max_size_gb     = var.database_max_size_gb
  
  # BACKUP configuration
  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  
  tags = local.common_tags
  
  # IMPORTANT: Wait for networking to be ready!
  depends_on = [
    module.networking,
    module.security
  ]
}