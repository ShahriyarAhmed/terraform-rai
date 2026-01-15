resource "azurerm_storage_account" "functionstorage" {
  name                     = "${local.prefix}${local.region_code}${local.ouscoll_app_name}${var.environment}"
  resource_group_name      = var.resource_group_name #azurerm_resource_group.main.name
  location                 = var.resource_group_location #azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

# Private Endpoint for Blob Storage
resource "azurerm_private_endpoint" "endpoint_function_storage_blob" {
  name                          = "${local.prefix}-${local.region_code}-pep-sa-blob-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name           = var.resource_group_name #azurerm_resource_group.main.name
  location                      = var.resource_group_location #azurerm_resource_group.main.location
  custom_network_interface_name = "${local.prefix}-${local.region_code}-pep-sa-blob-${local.ouscoll_app_name}-${var.environment}-nic"
  subnet_id                     = var.privatelink_subnet_id #azurerm_subnet.privatelink.id
  private_service_connection {
    name                           = "storage-blob-connection"
    private_connection_resource_id = azurerm_storage_account.functionstorage.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name = "privatelink_blob_core_windows_net"
    private_dns_zone_ids = [
      var.private_dns_zone_blob_id #data.azurerm_private_dns_zone.blob.id
    ]
  }
  tags = var.tags
}

# Private Endpoint for Queue Storage
resource "azurerm_private_endpoint" "endpoint_function_storage_queue" {
  name                          = "${local.prefix}-${local.region_code}-pep-sa-queue-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name           = var.resource_group_name #azurerm_resource_group.main.name
  location                      = var.resource_group_location #azurerm_resource_group.main.location
  custom_network_interface_name = "${local.prefix}-${local.region_code}-pep-sa-queue-${local.ouscoll_app_name}-${var.environment}-nic"
  subnet_id                     = var.privatelink_subnet_id #azurerm_subnet.privatelink.id

  private_service_connection {
    name                           = "storage-queue-connection"
    private_connection_resource_id = azurerm_storage_account.functionstorage.id
    is_manual_connection           = false
    subresource_names              = ["queue"]
  }

  private_dns_zone_group {
    name = "privatelink_queue_core_windows_net"
    private_dns_zone_ids = [
      var.private_dns_zone_queue_id #data.azurerm_private_dns_zone.queue.id
    ]
  }

  tags = var.tags
}

resource "azurerm_storage_queue" "live_slot" {
  name                 = "${local.ouscoll_app_name}-live-queue"
  storage_account_name = azurerm_storage_account.functionstorage.name
}

resource "azurerm_storage_queue" "staging_slot" {
  name                 = "${local.ouscoll_app_name}-staging-queue"
  storage_account_name = azurerm_storage_account.functionstorage.name
}

resource "azurerm_private_endpoint" "endpoint_function_storage_blob_westus2_link" {
  name                = "${local.prefix}-${local.region_code}-pep-sa-blob-link-westus2-${var.environment}"
  location            = "West US 2"
  resource_group_name = var.resource_group_name #azurerm_resource_group.main.name

  subnet_id                     = var.privatelink_westus2_id #data.azurerm_subnet.privatelink_westus2.id
  custom_network_interface_name = "${local.prefix}-${local.region_code}-nic-sa-blob-link-westus2-${var.environment}"

  private_service_connection {
    name                           = "storage-blob-westus2-connection"
    private_connection_resource_id = azurerm_storage_account.functionstorage.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  # Automatic DNS registration - equivalent to Azure Portal "Add DNS zone configuration"
  private_dns_zone_group {
    name                 = "privatelink-blob-core-windows-net"
    private_dns_zone_ids = [var.private_dns_zone_blob_id] #data.azurerm_private_dns_zone.blob.id
  }

  tags = var.tags
}