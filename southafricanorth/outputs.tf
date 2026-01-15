# ===================================================================
# Outputs for OUS Collector API - South Africa North
# ===================================================================

# Resource Group
# --------------
output "resource_group_name" {
  description = "Name of the resource group"
  value       = module.ouscoll_rg_network.resource_group_name
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       =  module.ouscoll_rg_network.resource_group_id
}

# Virtual Network
# ---------------
output "vnet_name" {
  description = "Name of the virtual network"
  value       = module.ouscoll_rg_network.vnet_name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.ouscoll_rg_network.vnet_id
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = module.ouscoll_rg_network.vnet_address_space
}

# # Subnets
# # -------
# output "function_app_subnet_id" {
#   description = "ID of the Function App subnet"
#   value       = azurerm_subnet.function_app.id
# }

# output "function_app_subnet_name" {
#   description = "Name of the Function App subnet"
#   value       = azurerm_subnet.function_app.name
# }

# output "private_link_subnet_id" {
#   description = "ID of the Private Link subnet"
#   value       = azurerm_subnet.private_link.id
# }

# output "private_link_subnet_name" {
#   description = "Name of the Private Link subnet"
#   value       = azurerm_subnet.private_link.name
# }

# # Storage Account
# # ---------------
# output "storage_account_name" {
#   description = "Name of the Function App storage account"
#   value       = azurerm_storage_account.function.name
# }

# output "storage_account_id" {
#   description = "ID of the Function App storage account"
#   value       = azurerm_storage_account.function.id
# }

# # App Service Plan
# # ----------------
# output "app_service_plan_name" {
#   description = "Name of the App Service Plan"
#   value       = azurerm_service_plan.function.name
# }

# output "app_service_plan_id" {
#   description = "ID of the App Service Plan"
#   value       = azurerm_service_plan.function.id
# }

# # Function App
# # ------------
# output "function_app_name" {
#   description = "Name of the Function App"
#   value       = azurerm_linux_function_app.main.name
# }

# output "function_app_id" {
#   description = "ID of the Function App"
#   value       = azurerm_linux_function_app.main.id
# }

# output "function_app_default_hostname" {
#   description = "Default hostname of the Function App"
#   value       = azurerm_linux_function_app.main.default_hostname
# }

# output "function_app_identity_principal_id" {
#   description = "Principal ID of the Function App managed identity"
#   value       = azurerm_linux_function_app.main.identity[0].principal_id
# }

# output "function_app_outbound_ip_addresses" {
#   description = "Outbound IP addresses of the Function App"
#   value       = azurerm_linux_function_app.main.outbound_ip_addresses
# }

# Summary
# -------
output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    environment    = var.environment
    region         = "southafricanorth"
    resource_group = module.ouscoll_rg_network.resource_group_name #azurerm_resource_group.main.name
    vnet_name      = module.ouscoll_rg_network.vnet_name #azurerm_virtual_network.main.name
    # function_app_name = azurerm_linux_function_app.main_live_slot.name
    # function_app_url  = "https://${azurerm_linux_function_app.main_live_slot.default_hostname}"
  }
}
