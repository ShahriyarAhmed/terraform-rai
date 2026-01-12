data "azurerm_private_dns_zone" "database" {
  name                = var.private_dns_zone_database
  resource_group_name = var.rg_dns_record
  provider            = azurerm.raisonance_global_subscription
}

data "azurerm_private_dns_zone" "azurewebsites" {
  name                = var.private_dns_zone_azurewebsites
  resource_group_name = var.rg_dns_record
  provider            = azurerm.raisonance_global_subscription
}

data "azurerm_private_dns_zone" "queue" {
  name                = var.private_dns_zone_queue
  resource_group_name = var.rg_dns_record
  provider            = azurerm.raisonance_global_subscription
}

data "azurerm_private_dns_zone" "blob" {
  name                = var.private_dns_zone_blob
  resource_group_name = var.rg_dns_record
  provider            = azurerm.raisonance_global_subscription
}

data "azurerm_private_dns_zone" "vault" {
  name                = var.private_dns_zone_vault
  resource_group_name = var.rg_dns_record
  provider            = azurerm.raisonance_global_subscription
}

