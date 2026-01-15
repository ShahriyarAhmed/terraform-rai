output "service_plan_id" {
  description = "ID of the service plan"
  value       = azurerm_service_plan.functionapp.id
}