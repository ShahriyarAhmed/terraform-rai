resource "azurerm_service_plan" "functionapp" {
  name                = "${local.prefix}-${local.region_code}-asp-func-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Linux"
  sku_name            = "P1v3"
  tags                = var.tags
}

resource "azurerm_service_plan" "ouscoll_app_service_plan" {
  name                = "${local.prefix}-${local.region_code}-asp-app-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Windows"
  sku_name            = "P1v3"
  tags                = var.tags
}
