# ============================================
# RESOURCE GROUP OUTPUTS
# ============================================

output "resource_group_name" {
  description = "Name of the resource group containing all resources"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "Resource group ID (for automation)"
  value       = azurerm_resource_group.main.id
}

# ============================================
# NETWORKING OUTPUTS
# ============================================

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = module.networking.vnet_name
}

output "vnet_id" {
  description = "Virtual Network ID"
  value       = module.networking.vnet_id
}

output "database_subnet_id" {
  description = "ID of the database subnet (private network)"
  value       = module.networking.database_subnet_id
}

# ============================================
# DATABASE OUTPUTS
# ============================================

output "sql_server_name" {
  description = "Name of the SQL Server"
  value       = module.database.sql_server_name
}

output "sql_server_fqdn" {
  description = "Fully Qualified Domain Name (connection URL)"
  value       = module.database.sql_server_fqdn
}

output "database_name" {
  description = "Name of the SQL database"
  value       = module.database.database_name
}

output "database_id" {
  description = "Database resource ID"
  value       = module.database.database_id
}

# ============================================
# PRIVATE ENDPOINT OUTPUTS
# ============================================

output "private_endpoint_ip" {
  description = "Private IP address of the SQL Server (INTERNAL ONLY)"
  value       = module.database.private_endpoint_ip
}

# ============================================
# CONNECTION STRING (SENSITIVE!)
# ============================================

output "connection_string_template" {
  description = "Connection string template (password not included)"
  value       = module.database.connection_string_template
}

# ============================================
# SECURITY OUTPUTS
# ============================================

output "network_security_group_id" {
  description = "ID of the Network Security Group (firewall rules)"
  value       = module.security.nsg_id
}

# ============================================
# DEPLOYMENT INFORMATION
# ============================================

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "location" {
  description = "Azure region"
  value       = var.location
}

# ============================================
# METADATA OUTPUTS
# ============================================

output "deployment_timestamp" {
  description = "When this deployment was created"
  value       = timestamp()
}