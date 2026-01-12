
resource "azurerm_log_analytics_workspace" "live_slot" {
  name                = "${local.prefix}-${local.region_code}-log-${var.environment}-live-slot"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "PerGB2018"
  tags                = var.tags
  retention_in_days   = var.environment == "prod" ? 60 : 30
}

resource "azurerm_log_analytics_workspace" "staging_slot" {
  name                = "${local.prefix}-${local.region_code}-log-${var.environment}-staging-slot"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "PerGB2018"
  tags                = var.tags
  retention_in_days   = 30
}
