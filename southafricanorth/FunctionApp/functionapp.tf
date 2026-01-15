# ===================================================================
# Shared App Settings - Single Point of Control
# ===================================================================
# These settings are common across all slots (live and staging)
# Only slot-specific overrides (like instrumentation keys, queue names, etc.) 
# should be defined in the individual slot configurations
# ===================================================================
# locals {
#   ouscoll_common_app_settings = {
#     # Azure Functions Core Settings
#     WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
#     WEBSITE_VNET_ROUTE_ALL              = "1"
#     WEBSITE_RUN_FROM_PACKAGE            = "1"
#     FUNCTIONS_EXTENSION_VERSION         = "~4"
#     AzureWebJobsDashboard               = var.functionstorage_primary_connection_string #azurerm_storage_account.functionstorage.primary_connection_string
#     AzureWebJobsStorage                 = var.functionstorage_primary_connection_string #azurerm_storage_account.functionstorage.primary_connection_string

#     # Database Configuration
#     DB_DRIVER   = "{ODBC Driver 18 for SQL Server}"
#     DB_DATABASE = azurerm_mssql_database.ouscoll_db.name
#     DB_SERVER   = azurerm_mssql_server.main.fully_qualified_domain_name
#     DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password.id})"
#     DB_USERNAME = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_username.id})"

#     # Storage Configuration
#     STORAGE_ACCOUNT = var.functionstorage_name #azurerm_storage_account.functionstorage.name
#     STORAGE_CONNSTR = var.functionstorage_primary_connection_string #azurerm_storage_account.functionstorage.primary_connection_string
#     STORAGE_KEY     = var.functionstorage_primary_access_key #azurerm_storage_account.functionstorage.primary_access_key

#     # Application Configuration
#     APILOGLEVEL                = "1"
#     DESIRED_COUGHS             = "20"
#     LOCKOUT_MINUTES            = "30"
#     LOOKBACK_MINUTES           = "30"
#     MAX_HOURS_SINCE_TEST       = "240"
#     MAXIMUM_SAMPLES            = "10"
#     MINIMUM_SAMPLES            = "3"
#     PORTAL_SESSION_TIMEOUT     = "15"
#     SAMPLES_PER_SET            = "5"
#     VALIDATION_MAXIMUM_RETRIES = "4"
#     VALIDATION_MINIMUM_COUGHS  = "10"
#     PANNS_MINIMUM              = "0.15"

#     # Mail Database Configuration
#     MAIL_DB_DATABASE = "audible"
#     MAIL_DB_SERVER   = "audiblehealth.database.windows.net"
#     MAIL_DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.audible_mail_db_password.id})"
#     MAIL_DB_USERNAME = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.audible_mail_db_username.id})"

#     # Key Vault Secret References (Shared across all slots)
#     APPKEYS               = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_func_appkeys.id})"
#     PORTAL_PASSWORD_SALT  = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_portal_password_salt.id})"
#     SPLITKEY              = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.aksw2v_splitter_nativesr_v2_0_key.id})"
#     STRIPE_API_KEY        = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.stripe_api_key.id})"
#     STRIPE_SIGNING_SECRET = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.stripe_signing_secret.id})"
#     TWILIONUMBER          = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_number.id})"
#     TWILIOSERVICESID      = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_service_id.id})"
#     TWILIOSID             = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_sid.id})"
#     TWILIOTOKEN           = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_token.id})"

#     # External Services
#     SPLITURL            = "http://10.224.0.200:80/api/v1/service/aksw2v-splitter-nativesr-v2-0/score"
#     WEB_CONTACT_API_URL = "https://raisonanceadminapp.azurewebsites.net/api/webcontact"
#     TESTSMSTEMPLATE     = "AudibleHealth AI, Inc. has sent you a one-time, mobile screening test. \n\nClick this secure link: @@test_url@@/collector/{0}/{1}\n\nReply STOP to opt out. \n- - - - - \nThis test is for study purposes only."
#   }
# }


resource "azurerm_application_insights" "ouscoll_appi_live_slot" {
  name                = "${local.prefix}-${local.region_code}-appi-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name = var.resource_group_name #azurerm_resource_group.main.name
  location            = var.resource_group_location #azurerm_resource_group.main.location
  application_type    = "web"
  workspace_id        = var.log_analytics_workspace_live_id #azurerm_log_analytics_workspace.live_slot.id
}

resource "azurerm_application_insights" "ouscoll_appi_staging_slot" {
  name                = "${local.prefix}-${local.region_code}-appi-${local.ouscoll_app_name}-${var.environment}-slot-stg"
  resource_group_name = var.resource_group_name #azurerm_resource_group.main.name
  location            = var.resource_group_location #azurerm_resource_group.main.location
  application_type    = "web"
  workspace_id        = var.log_analytics_workspace_staging_id #azurerm_log_analytics_workspace.staging_slot.id
}

resource "azurerm_linux_function_app" "ouscoll_live_slot" {
  name                       = "${local.prefix}-${local.region_code}-func-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name        = var.resource_group_name #azurerm_resource_group.main.name
  location                   = var.resource_group_location #azurerm_resource_group.main.location
  service_plan_id            = var.app_service_plan_id #azurerm_service_plan.functionapp.id
  storage_account_name       = var.functionstorage_name #azurerm_storage_account.functionstorage.name
  storage_account_access_key = var.functionstorage_primary_access_key #azurerm_storage_account.functionstorage.primary_access_key

  virtual_network_subnet_id = var.funcapp_subnet_id #azurerm_subnet.functionapp.id

  identity {
    type = "SystemAssigned"
  }

  app_settings = merge(
    var.ouscoll_common_app_settings,
    {
      # Live Slot Specific Settings
      AzureFunctionsWebHost__hostid  = "${local.prefix}-${local.region_code}-func-${local.ouscoll_app_name}-${var.environment}"
      APPINSIGHTS_INSTRUMENTATIONKEY = azurerm_application_insights.ouscoll_appi_live_slot.instrumentation_key
      QUEUE_NAME                     = var.azurerm_storage_queue_live_slot_name #azurerm_storage_queue.live_slot.name
      TEST_URL                       = "https://${var.webapp_live_slot_hostname }" #azurerm_windows_web_app.ouscoll_live_slot.default_hostname
    }
  )

  site_config {
    always_on = false

    cors {
      allowed_origins = [
        "https://${var.webapp_live_slot_hostname}", #azurerm_windows_web_app.ouscoll_live_slot.default_hostname
        "https://${var.webapp_staging_slot_hostname }" #azurerm_windows_web_app_slot.ouscoll_staging_slot.default_hostname
      ]
      support_credentials = true
    }

    application_stack {
      docker {
        registry_url      = "https://${var.acr_login_server}" #data.azurerm_container_registry.acr.login_server
        image_name        = "ouscollector/api"
        image_tag         = "latest"
        registry_username = var.acr_admin_username #data.azurerm_container_registry.acr.admin_username
        registry_password = "@Microsoft.KeyVault(SecretUri=${var.acr_keyvault_secret_ahcontainerregistry1_registry_server_password_id})" #data.azurerm_key_vault_secret.ahcontainerregistry1_registry_server_password.id
      }
    }
  }

}

resource "azurerm_private_endpoint" "ouscoll_function_pe" {
  name                          = "${local.prefix}-${local.region_code}-pep-func-${local.ouscoll_app_name}-${var.environment}"
  resource_group_name           = var.resource_group_name #azurerm_resource_group.main.name
  location                      = var.resource_group_location#azurerm_resource_group.main.location
  subnet_id                     = var.privatelink_subnet_id #azurerm_subnet.privatelink.id
  tags                          = var.tags
  custom_network_interface_name = "${local.prefix}-${local.region_code}-pep-func-${local.ouscoll_app_name}-${var.environment}-nic"

  private_service_connection {
    name                           = "function-${local.ouscoll_app_name}-${var.environment}-connection"
    is_manual_connection           = "false"
    private_connection_resource_id = azurerm_linux_function_app.ouscoll_live_slot.id
    subresource_names              = ["sites"]
  }

  private_dns_zone_group {
    name = "privatelink_azurewebsites_net"
    private_dns_zone_ids = [
      var.private_dns_zone_azurewebsites_id #data.azurerm_private_dns_zone.azurewebsites.id
    ]
  }

}

#Function App - STG Slot

resource "azurerm_linux_function_app_slot" "ouscoll_staging_slot" {
  name                       = "staging"
  storage_account_name       = var.functionstorage_name#azurerm_storage_account.functionstorage.name
  storage_account_access_key = var.functionstorage_primary_access_key #azurerm_storage_account.functionstorage.primary_access_key
  function_app_id            = azurerm_linux_function_app.ouscoll_live_slot.id
  virtual_network_subnet_id  = var.funcapp_subnet_id #azurerm_subnet.functionapp.id

  identity {
    type = "SystemAssigned"
  }

  app_settings = merge(
    var.ouscoll_common_app_settings,
    {
      # Staging Slot Specific Settings
      AzureFunctionsWebHost__hostid  = "${local.prefix}-${local.region_code}-func-${local.ouscoll_app_name}-${var.environment}-stg"
      APPINSIGHTS_INSTRUMENTATIONKEY = azurerm_application_insights.ouscoll_appi_staging_slot.instrumentation_key
      QUEUE_NAME                     = var.azurerm_storage_queue_staging_slot_name #azurerm_storage_queue.staging_slot.name
      TEST_URL                       = "https://${var.webapp_staging_slot_hostname}" #azurerm_windows_web_app_slot.ouscoll_staging_slot.default_hostname
    }
  )

  site_config {

    cors {
      allowed_origins = [
        "https://${var.webapp_live_slot_hostname}", #azurerm_windows_web_app.ouscoll_live_slot.default_hostname
        "https://${var.webapp_staging_slot_hostname}" #azurerm_windows_web_app_slot.ouscoll_staging_slot.default_hostname
      ]
      support_credentials = true
    }

    application_stack {
      docker {
        registry_url      = "https://${var.acr_login_server}" #data.azurerm_container_registry.acr.login_server
        image_name        = "ouscollector/api"
        image_tag         = "latest"
        registry_username = var.acr_admin_username #data.azurerm_container_registry.acr.admin_username
        registry_password = var.acr_admin_password #data.azurerm_container_registry.acr.admin_password
      }
    }
  }
}

# NOTE: Function App slots share the same private endpoint as the main function app
# The private endpoint for the main function app (ouscoll_function_pe) automatically covers all slots
# Slots are accessed via the same private IP with slot-specific URLs:

# Grant Function App (live slot) access to Key Vault secrets
resource "azurerm_role_assignment" "ouscoll_func_live_kv_secrets_user" {
  scope                = local.shared_key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_function_app.ouscoll_live_slot.identity[0].principal_id
}

# Grant Function App staging slot access to Key Vault secrets
resource "azurerm_role_assignment" "ouscoll_func_staging_kv_secrets_user" {
  scope                = local.shared_key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_function_app_slot.ouscoll_staging_slot.identity[0].principal_id
}