output "nsg_id" {
  value = azurerm_network_security_group.database.id
}
output "nsg_name" {
  value = azurerm_network_security_group.database.name
}