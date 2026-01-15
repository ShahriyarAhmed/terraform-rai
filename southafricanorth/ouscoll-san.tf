module "ouscoll_rg_network" {
    source = "./networking"
    providers = {
    azurerm = azurerm.raisonance_global_subscription
    }
    private_dns_zone_az_websites_name = data.azurerm_private_dns_zone.azurewebsites.name
    private_dns_zone_blob_name = data.azurerm_private_dns_zone.blob.name
    private_dns_zone_db_name = data.azurerm_private_dns_zone.database.name
    private_dns_zone_queue_name = data.azurerm_private_dns_zone.queue.name
    private_dns_zone_vault_name = data.azurerm_private_dns_zone.vault.name
}

module "storage" {
  source = "./Storage"
  resource_group_name = module.ouscoll_rg_network.resource_group_name
  privatelink_subnet_id = module.ouscoll_rg_network.privatelink_subnet_id
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  private_dns_zone_blob_id = data.azurerm_private_dns_zone.blob.id
  private_dns_zone_queue_id = data.azurerm_private_dns_zone.queue.id
  privatelink_westus2_id = data.azurerm_subnet.privatelink_westus2.id
}

module "funcapp_svc_plan" {
  source = "./ServicePlan"
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  resource_group_name = module.ouscoll_rg_network.resource_group_name
  sku_name = "P1v3"
  os_type = "Linux"
}

module "webapp_svc_plan" {
  source = "./ServicePlan"
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  resource_group_name = module.ouscoll_rg_network.resource_group_name
  sku_name = "P1v3"
  os_type = "Windows"
}

module "ouscoll_sqlserver"{
  source = "./DB"
  tenant_id = data.azurerm_client_config.current.tenant_id
  privatelink_subnet_id = module.ouscoll_rg_network.privatelink_subnet_id
  privatelink_westus2_id = data.azurerm_subnet.privatelink_westus2.id
  rai_san_ouscoll_sqldb_user_password_value = data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password.value
  azurerm_private_dns_zone_db_id = data.azurerm_private_dns_zone.database.id
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  resource_group_name = module.ouscoll_rg_network.resource_group_name 
  rai_san_sql_admin_username = data.azurerm_key_vault_secret.rai_san_sql_admin_username.value
  rai_san_ouscoll_sqldb_user_password = data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password
  rai_san_sql_admin_password = data.azurerm_key_vault_secret.rai_san_sql_admin_password.value
}

module "log_analytics_ouscoll_live_slot" {
    source = "./logworkspace"
    resource_group_location = module.ouscoll_rg_network.resource_group_location
    resource_group_name = module.ouscoll_rg_network.resource_group_name
    retention = 60
}
module "log_analytics_ouscoll_staging_slot" {
    source = "./logworkspace"
    resource_group_location = module.ouscoll_rg_network.resource_group_location
    resource_group_name = module.ouscoll_rg_network.resource_group_name
    retention = 30
}

module "ouscoll_webapp" {
  source = "./WebApp"
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  resource_group_name = module.ouscoll_rg_network.resource_group_name
  webapp_subnet_id = module.ouscoll_rg_network.webapp_subnet_id
  app_service_plan_id = module.webapp_svc_plan.service_plan_id
  private_dns_zone_az_websites_id = data.azurerm_private_dns_zone.azurewebsites.id
  privatelink_subnet_id = module.ouscoll_rg_network.privatelink_subnet_id
}
module "ouscoll_func_app" {
  source = "./FunctionApp"
  key_vault_shared_dev = data.azurerm_key_vault.shared_dev
  key_vault_shared_prd = data.azurerm_key_vault.shared_prd
  resource_group_location = module.ouscoll_rg_network.resource_group_location
  resource_group_name = module.ouscoll_rg_network.resource_group_name 
  funcapp_subnet_id = module.ouscoll_rg_network.funcapp_subnet_id
  functionstorage_name = module.storage.functionstorage_name
  private_dns_zone_azurewebsites_id = data.azurerm_private_dns_zone.azurewebsites.id
  privatelink_subnet_id = module.ouscoll_rg_network.privatelink_subnet_id
  functionstorage_primary_access_key = module.storage.functionstorage_primary_access_key
  azurerm_storage_queue_live_slot_name = module.storage.azurerm_storage_queue_live_slot_name
  acr_admin_password = data.azurerm_container_registry.acr.admin_password
  acr_admin_username = data.azurerm_container_registry.acr.admin_username
  acr_keyvault_secret_ahcontainerregistry1_registry_server_password_id = data.azurerm_key_vault_secret.ahcontainerregistry1_registry_server_password.id
  acr_login_server = data.azurerm_container_registry.acr.login_server
  app_service_plan_id = module.funcapp_svc_plan.service_plan_id
  azurerm_storage_queue_staging_slot_name = module.storage.azurerm_storage_queue_staging_slot_name
  webapp_live_slot_hostname = module.ouscoll_webapp.webapp_live_slot_hostname
  webapp_staging_slot_hostname = module.ouscoll_webapp.webapp_staging_slot_hostname
  log_analytics_workspace_live_id = module.log_analytics_ouscoll_live_slot.log_analytics_workspace_id
  log_analytics_workspace_staging_id = module.log_analytics_ouscoll_staging_slot.log_analytics_workspace_id
  ouscoll_common_app_settings = {
    # Azure Functions Core Settings
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    WEBSITE_VNET_ROUTE_ALL              = "1"
    WEBSITE_RUN_FROM_PACKAGE            = "1"
    FUNCTIONS_EXTENSION_VERSION         = "~4"
    AzureWebJobsDashboard               = module.storage.functionstorage_primary_connection_string #azurerm_storage_account.functionstorage.primary_connection_string
    AzureWebJobsStorage                 = module.storage.functionstorage_primary_connection_string #azurerm_storage_account.functionstorage.primary_connection_string

    # Database Configuration
    DB_DRIVER   = "{ODBC Driver 18 for SQL Server}"
    DB_DATABASE = module.ouscoll_sqlserver.ouscoll_db_name #azurerm_mssql_database.ouscoll_db.name
    DB_SERVER   = module.ouscoll_sqlserver.fully_qualified_domain_name #azurerm_mssql_server.main.fully_qualified_domain_name
    DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_password.id})"
    DB_USERNAME = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_sqldb_user_username.id})"

    # Storage Configuration
    STORAGE_ACCOUNT = module.storage.functionstorage_name #azurerm_storage_account.functionstorage.name
    STORAGE_CONNSTR = module.storage.functionstorage_primary_connection_string  #azurerm_storage_account.functionstorage.primary_connection_string
    STORAGE_KEY     =module.storage.functionstorage_primary_access_key #azurerm_storage_account.functionstorage.primary_access_key

    # Application Configuration
    APILOGLEVEL                = "1"
    DESIRED_COUGHS             = "20"
    LOCKOUT_MINUTES            = "30"
    LOOKBACK_MINUTES           = "30"
    MAX_HOURS_SINCE_TEST       = "240"
    MAXIMUM_SAMPLES            = "10"
    MINIMUM_SAMPLES            = "3"
    PORTAL_SESSION_TIMEOUT     = "15"
    SAMPLES_PER_SET            = "5"
    VALIDATION_MAXIMUM_RETRIES = "4"
    VALIDATION_MINIMUM_COUGHS  = "10"
    PANNS_MINIMUM              = "0.15"

    # Mail Database Configuration
    MAIL_DB_DATABASE = "audible"
    MAIL_DB_SERVER   = "audiblehealth.database.windows.net"
    MAIL_DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.audible_mail_db_password.id})"
    MAIL_DB_USERNAME = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.audible_mail_db_username.id})"

    # Key Vault Secret References (Shared across all slots)
    APPKEYS               = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_func_appkeys.id})"
    PORTAL_PASSWORD_SALT  = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.rai_san_ouscoll_portal_password_salt.id})"
    SPLITKEY              = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.aksw2v_splitter_nativesr_v2_0_key.id})"
    STRIPE_API_KEY        = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.stripe_api_key.id})"
    STRIPE_SIGNING_SECRET = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.stripe_signing_secret.id})"
    TWILIONUMBER          = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_number.id})"
    TWILIOSERVICESID      = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_service_id.id})"
    TWILIOSID             = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_sid.id})"
    TWILIOTOKEN           = "@Microsoft.KeyVault(SecretUri=${data.azurerm_key_vault_secret.twilio_token.id})"

    # External Services
    SPLITURL            = "http://10.224.0.200:80/api/v1/service/aksw2v-splitter-nativesr-v2-0/score"
    WEB_CONTACT_API_URL = "https://raisonanceadminapp.azurewebsites.net/api/webcontact"
    TESTSMSTEMPLATE     = "AudibleHealth AI, Inc. has sent you a one-time, mobile screening test. \n\nClick this secure link: @@test_url@@/collector/{0}/{1}\n\nReply STOP to opt out. \n- - - - - \nThis test is for study purposes only."
  }
}
