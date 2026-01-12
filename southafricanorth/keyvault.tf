# ===================================================================
# Key Vault Data Sources
# ===================================================================
# References to existing shared Key Vaults in West US 3
# Using data sources with provider alias for consistency with other
# cross-subscription resources (DNS, ACR)
# ===================================================================

# Data source for Production Key Vault
data "azurerm_key_vault" "shared_prd" {
  name                = var.shared_key_vault_name_prd
  resource_group_name = var.shared_key_vault_resource_group_prd
  provider            = azurerm.keyvault_subscription
}

# Data source for Development Key Vault
data "azurerm_key_vault" "shared_dev" {
  name                = var.shared_key_vault_name_dev
  resource_group_name = var.shared_key_vault_resource_group_dev
  provider            = azurerm.keyvault_subscription
}


