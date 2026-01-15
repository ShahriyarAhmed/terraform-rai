
resource "azurerm_log_analytics_workspace" "main" {
  name                = "${local.prefix}-${local.region_code}-log-${var.environment}-live-slot"
  resource_group_name = var.resource_group_name #azurerm_resource_group.main.name
  location            = var.resource_group_location #azurerm_resource_group.main.location
  sku                 = "PerGB2018"
  tags                = var.tags
  retention_in_days   = var.retention
}