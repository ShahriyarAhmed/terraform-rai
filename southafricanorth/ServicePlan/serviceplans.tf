resource "azurerm_service_plan" "functionapp" {
  name                = "${local.prefix}-${local.region_code}-asp-func-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name = var.resource_group_name #azurerm_resource_group.main.name
  location            =  var.resource_group_location #azurerm_resource_group.main.location
  os_type             = var.os_type
  sku_name            = var.sku_name
  tags                = var.tags
}
