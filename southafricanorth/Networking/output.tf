output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}
output "resource_group_location" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.location
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

# Virtual Network
# ---------------
output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = azurerm_virtual_network.main.address_space
}

output "funcapp_subnet_id" {
  description = "Fucntion App subnet ID"
  value       = azurerm_subnet.functionapp.id
}

output "privatelink_subnet_id" {
  description = "Fucntion App subnet ID"
  value       = azurerm_subnet.privatelink.id
}

output "webapp_subnet_id" {
  description = "Fucntion App subnet ID"
  value       = azurerm_subnet.webapp.id
}