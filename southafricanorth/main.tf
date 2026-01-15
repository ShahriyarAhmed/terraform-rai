# ===================================================================
# OUS Collector API - South Africa North - Minimal Test Configuration
# ===================================================================
# This is a minimal setup to test VNet and Function App deployment
# Following naming convention: {prefix}-{region}-{type}-{name}-{env}
# ===================================================================
# 
# NOTE: Networking resources (RG, VNet, Subnets, NSGs) are in networking.tf
# This file contains application resources only.
# ===================================================================

# Local variables for resource naming
locals {
  region_code      = "san" # South Africa North
  location         = "southafricanorth"
  prefix           = "rai"
  ouscoll_app_name = "ouscoll"

  # Standard naming pattern: {prefix}-{region}-{type}-{name}-{env}
  resource_group_name = "${local.prefix}-${local.region_code}-rg-${var.environment}"
  vnet_name           = "${local.prefix}-${local.region_code}-vnet-genspoke-${var.environment}"

  # Shared Key Vault selection based on environment (using data source)
  shared_key_vault    = var.environment == "prd" ? data.azurerm_key_vault.shared_prd : data.azurerm_key_vault.shared_dev
  shared_key_vault_id = local.shared_key_vault.id

  # Common tags
  common_tags = {
    Environment = var.environment
    Application = "south-africa-north-resources"
    ManagedBy   = "Terraform"
    Region      = local.location
    CostCenter  = "Engineering"
    CreatedDate = "2025-10-31"
  }
}

data "azurerm_container_registry" "acr" {
  name                = "ahcontainerregistry1"
  resource_group_name = "data-science-rg"
  provider            = azurerm.raisonance_subscription
}

# Get current Azure client configuration for role assignment
data "azurerm_client_config" "current" {}

# ===================================================================
# CRITICAL WARNING: Cross-region Key Vault Private Endpoint
# ===================================================================
# ⚠️  WARNING: This private endpoint shares DNS records with the primary
#     Key Vault private endpoint in West US 3. Deleting this resource
#     may cascade and delete the primary DNS record, breaking connectivity
#     for all other resources that depend on the primary endpoint.
#
# 🛡️  PROTECTION: This resource has lifecycle protection enabled.
#     To delete, first remove the lifecycle rule, then plan/apply.
#
# 📋  DEPENDENCIES: Before deleting, ensure:
#     1. No other resources depend on Key Vault access from this region
#     2. Alternative connectivity method is in place
#     3. Primary Key Vault endpoint DNS records are preserved
# ===================================================================

# Cross-region private endpoint for shared Key Vault access
resource "azurerm_private_endpoint" "key_vault_current_region_link" {
  name                = "${local.prefix}-${local.shared_key_vault.location}-pep-keyvault-link-${local.region_code}-${var.environment}"
  location            = local.location
  resource_group_name = module.ouscoll_rg_network.resource_group_name

  subnet_id                     = module.ouscoll_rg_network.privatelink_subnet_id #azurerm_subnet.privatelink.id
  custom_network_interface_name = "${local.prefix}-${local.shared_key_vault.location}-nic-keyvault-link-${local.region_code}-${var.environment}"

  private_service_connection {
    name                           = "shared-keyvault-${local.shared_key_vault.location}-connection"
    private_connection_resource_id = local.shared_key_vault_id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  # DNS registration for local resolution
  # WARNING: Shares DNS zone with primary Key Vault endpoint
  private_dns_zone_group {
    name                 = "privatelink-vaultcore-azure-net"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.vault.id]
  }

  # ===================================================================
  # 🛡️  LIFECYCLE PROTECTION
  # ===================================================================
  # Prevents accidental deletion that could cascade to primary DNS records
  # To delete: Comment out prevent_destroy, apply, then delete resource
  lifecycle {
    prevent_destroy = true
  }

  tags = merge(var.tags, {
    CriticalResource = "true"
    DNSShared       = "true"
    ProtectedBy     = "lifecycle-prevent-destroy"
    Warning         = "Deletion may affect primary Key Vault DNS records"
  })
}