# ===================================================================
# Networking Configuration - OUS Collector API
# South Africa North Region
# ===================================================================
# This file contains all networking resources:
# - Resource Group
# - Virtual Network (VNet)
# - Subnets
# - VNet Peering (if needed)
#
# Note: Network Security Groups (NSGs) removed for initial testing
# ===================================================================

# ===================================================================
# Resource Group
# ===================================================================

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0"
    }
  }
}


resource "azurerm_resource_group" "main" {
  name     ="${local.prefix}-${var.region_code}-rg-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# ===================================================================
# Virtual Network
# ===================================================================
# Production config: 10.64.128.0/18 (rai-southafrica-rg-prod)
# Address space: 10.64.128.0 - 10.64.191.255 (16,384 addresses)
resource "azurerm_virtual_network" "main" {
  name                = "${local.prefix}-${var.region_code}-vnet-genspoke-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = [var.vnet_address_space] # 10.64.128.0/18

  tags = merge(
    local.common_tags,
    {
      Name = "${local.prefix}-${var.region_code}-vnet-genspoke-${var.environment}" #vnetname
    }
  )
}

# Data source for Hub VNet in DNS subscription
data "azurerm_virtual_network" "hub_vnet" {
  name                = "rai-westus2-vnet-gblhub-prd"
  resource_group_name = "rai-westus2-rg-gblinfra-prd"
  #provider            = azurerm.raisonance_global_subscription
}

resource "azurerm_virtual_network_peering" "main_peering_to_prod_hub" {
  name                      = "${azurerm_virtual_network.main.name}-peer-to-${data.azurerm_virtual_network.hub_vnet.name}"
  resource_group_name       = azurerm_resource_group.main.name
  virtual_network_name      = azurerm_virtual_network.main.name
  remote_virtual_network_id = data.azurerm_virtual_network.hub_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true
}

# Reverse peering: Hub to Spoke (completes bidirectional peering)
resource "azurerm_virtual_network_peering" "prod_hub_peer_to_main" {
  name                      = "${data.azurerm_virtual_network.hub_vnet.name}-peer-to-${local.vnet_name}"
  resource_group_name       = data.azurerm_virtual_network.hub_vnet.resource_group_name
  virtual_network_name      = data.azurerm_virtual_network.hub_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.main.id
  #provider                  = azurerm.raisonance_global_subscription  # Use cross-subscription #provider

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true  # Hub provides gateway transit
  use_remote_gateways          = false # Hub doesn't use remote gateways
}

# Data source for AKS VNet in different subscription
data "azurerm_virtual_network" "aks_vnet" {
  name                = "aks-vnet-18273276"
  resource_group_name = "MC_data-science-rg_aks-prod-mlw_westus2"
  #provider            = azurerm.raisonance_subscription
}

resource "azurerm_virtual_network_peering" "main_peering_to_aks_vnet" {
  name                      = "${azurerm_virtual_network.main.name}-peer-to-${data.azurerm_virtual_network.aks_vnet.name}"
  resource_group_name       = azurerm_resource_group.main.name
  virtual_network_name      = azurerm_virtual_network.main.name
  remote_virtual_network_id = data.azurerm_virtual_network.aks_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# Reverse peering: AKS VNet to Main (completes bidirectional peering)
resource "azurerm_virtual_network_peering" "aks_vnet_18273276_to_main" {
  name                      = "${data.azurerm_virtual_network.aks_vnet.name}-peer-to-${local.vnet_name}"
  resource_group_name       = "${data.azurerm_virtual_network.aks_vnet.resource_group_name}"
  virtual_network_name      = "${data.azurerm_virtual_network.aks_vnet.name}"
  remote_virtual_network_id = azurerm_virtual_network.main.id
  #provider                  = azurerm.raisonance_subscription  # Use cross-subscription #provider

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false  # AKS VNet is not a gateway
  use_remote_gateways          = false  # Neither VNet provides gateway transit
}

# ===================================================================
# Subnets
# ===================================================================

# Private Link Subnet
# Pattern: privatelink-subnet-{env}
# Used for private endpoints (Storage, SQL, KeyVault, etc.)
resource "azurerm_subnet" "privatelink" {
  name                 = "privatelink-subnet-${var.environment}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.64.128.0/23"] # 507 IPs available
}

# OUS Collector Function App Subnet
# Pattern: asp-{region_code}-{appname}-func-subnet-{env}
# Delegated to Azure Functions for VNet integration
resource "azurerm_subnet" "functionapp" {
  name                 = "asp-${var.region_code}-func-subnet-${var.environment}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.64.136.128/26"] # 59 IPs available

  service_endpoints = [
    "Microsoft.Storage",
    "Microsoft.KeyVault",
    "Microsoft.Sql"
  ]

  delegation {
    name = "function-delegation"
    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
}

# OUS Collector Web App Subnet
# Pattern: asp-{region_code}-{appname}-web-subnet-{env}
# Delegated to Azure Web Apps for VNet integration
resource "azurerm_subnet" "webapp" {
  name                 = "asp-${var.region_code}-web-subnet-${var.environment}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.64.136.192/26"] # 59 IPs available

  service_endpoints = [
    "Microsoft.Storage",
    "Microsoft.KeyVault",
    "Microsoft.Sql"
  ]

  delegation {
    name = "webapp-delegation"
    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
}


# ---------------------
# Private DNS Zone Virtual Network Links
# ---------------------

resource "azurerm_private_dns_zone_virtual_network_link" "azurewebsites" {
  name                  = "${azurerm_virtual_network.main.name}-privatelink"
  resource_group_name   = var.rg_dns_record
  private_dns_zone_name = var.private_dns_zone_az_websites_name #data.azurerm_private_dns_zone.azurewebsites.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # Standard practice: auto-registration is for VMs, not private endpoints
  #provider              = azurerm.raisonance_global_subscription

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "queue" {
  name                  = "${azurerm_virtual_network.main.name}-privatelink"
  resource_group_name   = var.rg_dns_record
  private_dns_zone_name = var.private_dns_zone_queue_name #data.azurerm_private_dns_zone.queue.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # Standard practice: auto-registration is for VMs, not private endpoints
  #provider              = azurerm.raisonance_global_subscription
  tags                  = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  name                  = "${azurerm_virtual_network.main.name}-privatelink"
  resource_group_name   = var.rg_dns_record
  private_dns_zone_name = var.private_dns_zone_blob_name #data.azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # Standard practice: auto-registration is for VMs, not private endpoints
  #provider              = azurerm.raisonance_global_subscription
  tags                  = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "database" {
  name                  = "${azurerm_virtual_network.main.name}-privatelink"
  resource_group_name   = var.rg_dns_record
  private_dns_zone_name = var.private_dns_zone_db_name #data.azurerm_private_dns_zone.database.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # Standard practice: auto-registration is for VMs, not private endpoints
  #provider              = azurerm.raisonance_global_subscription

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "vault" {
  name                  = "${azurerm_virtual_network.main.name}-privatelink"
  resource_group_name   = var.rg_dns_record
  private_dns_zone_name = var.private_dns_zone_vault_name #data.azurerm_private_dns_zone.vault.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # Standard practice: auto-registration is for VMs, not private endpoints
  #provider              = azurerm.raisonance_global_subscription

  tags = var.tags
}