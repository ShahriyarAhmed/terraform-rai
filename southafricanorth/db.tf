# ===================================================================
# Database Configuration - OUS Collector API
# ===================================================================
# Azure SQL Server with private endpoint connectivity
# ===================================================================

# Azure AD group for SQL administrators
data "azuread_group" "sql_admins" {
  display_name     = "az.raigen.sql.admins.prd"
  security_enabled = true
}

resource "azurerm_mssql_server" "main" {
  name                         = "${local.prefix}-${local.region_code}-sql-${var.environment}"
  resource_group_name          = azurerm_resource_group.main.name
  location                     = azurerm_resource_group.main.location
  version                      = "12.0"
  administrator_login          = data.azurerm_key_vault_secret.rai_san_sql_admin_username.value
  administrator_login_password = data.azurerm_key_vault_secret.rai_san_sql_admin_password.value
  tags                         = var.tags

  azuread_administrator {
    login_username = "az.raigen.sql.admins.prd"
    object_id      = data.azuread_group.sql_admins.object_id  # Use Azure AD group object ID
    tenant_id      = data.azurerm_client_config.current.tenant_id
  }

}

resource "azurerm_private_endpoint" "sql_server_endpoint" {
  name                = "${local.prefix}-${local.region_code}-pep-sql-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  subnet_id                     = azurerm_subnet.privatelink.id
  custom_network_interface_name = "${local.prefix}-${local.region_code}-nic-sql-${var.environment}"

  private_service_connection {
    name                           = "sql-connection"
    private_connection_resource_id = azurerm_mssql_server.main.id
    is_manual_connection           = false
    subresource_names              = ["sqlServer"]
  }

  # Automatic DNS registration - equivalent to Azure Portal "Add DNS zone configuration"
  private_dns_zone_group {
    name                 = "privatelink_database_windows_net"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.database.id]
  }

  tags = var.tags
}

# Enable incase needed.
# resource "azurerm_mssql_firewall_rule" "sql_server_allow_azure_services" {
#   name             = "${local.prefix}-${local.region_code}-sql-server-allow-azure-services-${var.environment}"
#   server_id        = azurerm_mssql_server.main.id
#   start_ip_address = "0.0.0.0"
#   end_ip_address   = "0.0.0.0"
# }


resource "azurerm_mssql_elasticpool" "main" {
  name                = "${local.prefix}-${local.region_code}-sqlep-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  server_name         = azurerm_mssql_server.main.name
  max_size_gb         = var.environment == "prod" ? 500 : 100

  sku {
    name     = "StandardPool"
    tier     = "Standard"
    capacity = 50
  }

  per_database_settings {
    min_capacity = 0
    max_capacity = 50
  }

  tags = var.tags
}


resource "azurerm_mssql_database" "ouscoll_db" {
  name            = "${local.prefix}-${local.region_code}-sqldb-${local.ouscoll_app_name}-${var.environment}"
  server_id       = azurerm_mssql_server.main.id
  elastic_pool_id = azurerm_mssql_elasticpool.main.id
}

# Create SQL user 'collapi' with db_datareader and db_datawriter roles
# This requires executing SQL commands after the database is created
resource "null_resource" "create_rai_san_ouscoll_sql_db_user_collapi" {
  depends_on = [
    azurerm_mssql_database.ouscoll_db,
    azurerm_private_endpoint.sql_server_endpoint,
    data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password
  ]

  # Trigger recreation only if database changes
  # Password is stable (lifecycle ignore_changes on random_string), so no need to trigger on password_version
  triggers = {
    database_id = azurerm_mssql_database.ouscoll_db.id
  }

  provisioner "local-exec" {
    command = <<-EOT
      # Wait for private endpoint DNS propagation
      sleep 30
      
      # Drop and recreate login in master database to ensure password is up to date
      sqlcmd -S ${azurerm_mssql_server.main.fully_qualified_domain_name} \
        -d master \
        -U ${azurerm_mssql_server.main.administrator_login} \
        -P '${azurerm_mssql_server.main.administrator_login_password}' \
        -Q "IF EXISTS (SELECT * FROM sys.sql_logins WHERE name = 'collapi') DROP LOGIN collapi; CREATE LOGIN collapi WITH PASSWORD = '${data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password.value}';"
      
      # Drop and recreate user in target database, then assign roles
      sqlcmd -S ${azurerm_mssql_server.main.fully_qualified_domain_name} \
        -d ${azurerm_mssql_database.ouscoll_db.name} \
        -U ${azurerm_mssql_server.main.administrator_login} \
        -P '${azurerm_mssql_server.main.administrator_login_password}' \
        -Q "IF EXISTS (SELECT * FROM sys.database_principals WHERE name = 'collapi') DROP USER collapi; CREATE USER collapi FOR LOGIN collapi; ALTER ROLE db_datareader ADD MEMBER collapi; ALTER ROLE db_datawriter ADD MEMBER collapi;"
    EOT
  }
}

data "azurerm_subnet" "privatelink_westus2" {
  name                 = "sharedinfraservices-subnet"
  virtual_network_name = "rai-westus2-vnet-gblhub-prd"
  resource_group_name  = "rai-westus2-rg-gblinfra-prd"
}

# Allows resources in West US 2 to access the SQL Databases via Private Endpoint.
resource "azurerm_private_endpoint" "sql_server_westus2_link" {
  name                = "${local.prefix}-${local.region_code}-pep-sql-server-link-westus2-${var.environment}"
  location            = "West US 2"
  resource_group_name = azurerm_resource_group.main.name

  subnet_id                     = data.azurerm_subnet.privatelink_westus2.id
  custom_network_interface_name = "${local.prefix}-${local.region_code}-nic-sql-server-link-westus2-${var.environment}"

  private_service_connection {
    name                           = "sql-server-westus2-connection"
    private_connection_resource_id = azurerm_mssql_server.main.id
    is_manual_connection           = false
    subresource_names              = ["sqlServer"]
  }

  # Automatic DNS registration - equivalent to Azure Portal "Add DNS zone configuration"
  private_dns_zone_group {
    name                 = "privatelink-database-windows-net"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.database.id]
  }

  tags = var.tags
}
