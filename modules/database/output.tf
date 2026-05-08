# ============================================
# SQL SERVER OUTPUTS
# ============================================

output "sql_server_id" {
  description = "The ID of the SQL Server"
  value       = azurerm_mssql_server.main.id
}

output "sql_server_name" {
  description = "The name of the SQL Server"
  value       = azurerm_mssql_server.main.name
}

output "sql_server_fqdn" {
  description = "Fully Qualified Domain Name - USE THIS to connect!"
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}

# ============================================
# DATABASE OUTPUTS
# ============================================

output "database_id" {
  description = "The ID of the database"
  value       = azurerm_mssql_database.main.id
}

output "database_name" {
  description = "The name of the database"
  value       = azurerm_mssql_database.main.name
  
  # EXAMPLE: "appdb-dev"
  #
  # This is the database name, not the server name
  # One server can have multiple databases
}

# ============================================
# PRIVATE ENDPOINT OUTPUTS
# ============================================

output "private_endpoint_id" {
  description = "ID of the private endpoint"
  value       = azurerm_private_endpoint.sql.id
}

output "private_endpoint_ip" {
  description = "Private IP address of the SQL Server (INTERNAL ONLY!)"
  value       = azurerm_private_endpoint.sql.private_service_connection[0].private_ip_address

}

# ============================================
# CONNECTION STRING TEMPLATE
# ============================================

output "connection_string_template" {
  description = "Connection string template (password NOT included)"
  value       = "Server=tcp:${azurerm_mssql_server.main.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.main.name};User ID=${var.sql_admin_username};Password=<YOUR_PASSWORD_HERE>;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"

  sensitive = false  # Template is safe (no actual password)
}

# Alternative: Connection string parameters as separate outputs
output "connection_parameters" {
  description = "Connection parameters as a map"
  value = {
    server   = azurerm_mssql_server.main.fully_qualified_domain_name
    database = azurerm_mssql_database.main.name
    port     = 1433
    username = var.sql_admin_username
    # Password intentionally omitted!
  }
}

# ============================================
# SECURITY INFORMATION
# ============================================

output "private_dns_zone_name" {
  description = "Name of the private DNS zone"
  value       = azurerm_private_dns_zone.sql.name
  
  # EXAMPLE: "privatelink.database.windows.net"
  #
  # This is what makes private resolution work
}

output "public_network_access_enabled" {
  description = "Is public network access enabled? (Should be false!)"
  value       = azurerm_mssql_server.main.public_network_access_enabled
  
  # VERIFICATION:
  # -------------
  # This should ALWAYS be false for security
  # If true, someone misconfigured!
  #
  # false = ✅ Secure (private only)
  # true  = ⚠️  DANGER (publicly accessible!)
}

# ============================================
# BACKUP INFORMATION
# ============================================

output "backup_retention_days" {
  description = "Number of days backups are retained"
  value       = var.backup_retention_days
}

output "geo_redundant_backup_enabled" {
  description = "Are backups geo-redundant?"
  value       = var.geo_redundant_backup_enabled
}

# ============================================
# METADATA
# ============================================

output "database_sku" {
  description = "Database SKU (size/performance)"
  value       = azurerm_mssql_database.main.sku_name
  
  # EXAMPLE: "S0" or "P2"
  #
  # USE FOR:
  # - Cost tracking
  # - Performance monitoring
  # - Capacity planning
}

output "database_max_size_gb" {
  description = "Maximum database size in GB"
  value       = azurerm_mssql_database.main.max_size_gb
}