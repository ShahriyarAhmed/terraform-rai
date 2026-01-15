output "functionstorage_primary_connection_string" {
  description = "primary connection string of functionapp storage account"
  value       = azurerm_storage_account.functionstorage.primary_connection_string
}

output "functionstorage_name" {
  description = "Name of the functionapp storage account"
  value       = azurerm_storage_account.functionstorage.name
}

output "functionstorage_primary_access_key" {
  description = "Access key of the functionapp storage account"
  value       = azurerm_storage_account.functionstorage.primary_access_key
}

output "azurerm_storage_queue_live_slot_name" {
  value       = azurerm_storage_queue.live_slot.name
}

output "azurerm_storage_queue_staging_slot_name" {
  value       = azurerm_storage_queue.staging_slot.name
}