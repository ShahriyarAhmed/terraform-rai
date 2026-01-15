resource "azurerm_windows_web_app" "live_slot" {
  name                      = "${local.prefix}-${local.region_code}-app-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name       = var.resource_group_name #azurerm_resource_group.main.name
  location                  = var.resource_group_location #azurerm_resource_group.main.location
  service_plan_id           = var.app_service_plan_id #azurerm_service_plan.ouscoll_app_service_plan.id
  virtual_network_subnet_id = var.webapp_subnet_id #azurerm_subnet.webapp.id

  app_settings = {
    WEBSITE_RUN_FROM_PACKAGE        = "1",
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
  }
  site_config {}
}

# Windows Web App - Staging Slot
resource "azurerm_windows_web_app_slot" "staging_slot" {
  name                      = "staging"
  app_service_id            = azurerm_windows_web_app.live_slot.id
  virtual_network_subnet_id = var.webapp_subnet_id #azurerm_subnet.webapp.id
  app_settings = {
    WEBSITE_RUN_FROM_PACKAGE        = "1",
    WEBSITE_ENABLE_SYNC_UPDATE_SITE = "true"
  }
  site_config {}
}

resource "azurerm_private_endpoint" "ouscoll_app_pe" {
  name                          = "${local.prefix}-${local.region_code}-pep-app-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name           = var.resource_group_name #azurerm_resource_group.main.name
  location                      = var.resource_group_location #azurerm_resource_group.main.location
  subnet_id                     = var.privatelink_subnet_id #azurerm_subnet.privatelink.id
  tags                          = var.tags
  custom_network_interface_name = "${local.prefix}-${local.region_code}-pep-app-${local.ouscoll_app_name}-${var.environment}-nic"

  private_service_connection {
    name                           = "function-${local.ouscoll_app_name}-windows-connection"
    is_manual_connection           = "false"
    private_connection_resource_id = azurerm_windows_web_app.live_slot.id
    subresource_names              = ["sites"]
  }

  private_dns_zone_group {
    name = "privatelink_appservice_windows_net"
    private_dns_zone_ids = [
      var.private_dns_zone_az_websites_id #data.azurerm_private_dns_zone.azurewebsites.id
    ]
  }
}