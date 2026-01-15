output "webapp_live_slot_hostname" {
  value       = azurerm_windows_web_app.live_slot.default_hostname
}

output "webapp_staging_slot_hostname" {
  value       = azurerm_windows_web_app_slot.staging_slot.default_hostname
  }