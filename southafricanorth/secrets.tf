# Make sure all secrets are available in the shared Key Vault as per environment naming conventions.

# ----------------------------------------
# Sourth Africa North - OUS Collector Secrets
# ----------------------------------------

data "azurerm_key_vault_secret" "rai_san_ouscoll_func_appkeys" {
  name         = "rai-san-ouscoll-func-appkeys"
  key_vault_id = local.shared_key_vault_id
}
data "azurerm_key_vault_secret" "rai_san_ouscoll_sqldb_user_password" {
  name         = "rai-san-ouscoll-sqldb-user-password"
  key_vault_id = local.shared_key_vault_id
}
data "azurerm_key_vault_secret" "rai_san_ouscoll_sqldb_user_username" {
  name         = "rai-san-ouscoll-sqldb-user-username"
  key_vault_id = local.shared_key_vault_id
}
data "azurerm_key_vault_secret" "rai_san_sql_admin_password" {
  name         = "rai-san-sql-admin-password"
  key_vault_id = local.shared_key_vault_id
}
data "azurerm_key_vault_secret" "rai_san_sql_admin_username" {
  name         = "rai-san-sql-admin-username"
  key_vault_id = local.shared_key_vault_id
}
data "azurerm_key_vault_secret" "rai_san_ouscoll_portal_password_salt" {
  name         = "rai-san-ouscoll-portal-password-salt"
  key_vault_id = local.shared_key_vault_id
}

# Additional secrets for other shared resources
data "azurerm_key_vault_secret" "audible_mail_db_password" {
  name         = "audible-mail-db-password"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "audible_mail_db_username" {
  name         = "audible-mail-db-username"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "ahcontainerregistry1_registry_server_password" {
  name         = "ahcontainerregistry1-registry-server-password"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "twilio_token" {
  name         = "twilio-token"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "twilio_sid" {
  name         = "twilio-sid"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "twilio_service_id" {
  name         = "twilio-service-id"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "twilio_number" {
  name         = "twilio-number"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "aksw2v_splitter_nativesr_v2_0_key" {
  name         = "aksw2v-splitter-nativesr-v2-0-key"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "stripe_api_key" {
  name         = "stripe-api-key"
  key_vault_id = local.shared_key_vault_id
}

data "azurerm_key_vault_secret" "stripe_signing_secret" {
  name         = "stripe-signing-secret"
  key_vault_id = local.shared_key_vault_id
}


data "azurerm_subnet" "privatelink_westus2" {
  name                 = "sharedinfraservices-subnet"
  virtual_network_name = "rai-westus2-vnet-gblhub-prd"
  resource_group_name  = "rai-westus2-rg-gblinfra-prd"
}