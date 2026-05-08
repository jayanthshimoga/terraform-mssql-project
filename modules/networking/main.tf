# ============================================
# VIRTUAL NETWORK (VNet)
# ============================================
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags = var.tags
}

# ============================================
# DATABASE SUBNET
# ============================================

resource "azurerm_subnet" "database" {
  name                 = "snet-database-${var.environment}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  
  # IP range for this subnet
  address_prefixes     = var.database_subnet_prefix
  service_endpoints = [
    "Microsoft.Sql"  # Azure SQL Database
  ]

  delegation {
    name = "sql-delegation"
    
    service_delegation {
      name = "Microsoft.Sql/managedInstances"
      
      # Actions Azure SQL can perform
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"
      ]
    }
  }
}
  