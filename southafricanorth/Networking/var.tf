locals {
  prefix           = "rai"
  ouscoll_app_name = "ouscoll"

  # Standard naming pattern: {prefix}-{region}-{type}-{name}-{env}
  #resource_group_name = "${local.prefix}-${local.region_code}-rg-${var.environment}"
  #vnet_name           = "${local.prefix}-${local.region_code}-vnet-genspoke-${var.environment}"

  # Shared Key Vault selection based on environment (using data source)
#   shared_key_vault    = var.environment == "prd" ? data.azurerm_key_vault.shared_prd : data.azurerm_key_vault.shared_dev
#   shared_key_vault_id = local.shared_key_vault.id

#   # Common tags
  common_tags = {
    Environment = var.environment
    Application = "south-africa-north-resources"
    ManagedBy   = "Terraform"
    Region      = var.location
    CostCenter  = "Engineering"
    CreatedDate = "2025-10-31"
  }
}

variable "environment" {
  description = "Environment name (dev, stg, prd)"
  type        = string
  default     = "prd"

  validation {
    condition     = contains(["dev", "stg", "prd"], var.environment)
    error_message = "Environment must be dev, stg, or prd."
  }
}
variable "region_code" {
  default = "san"
}
variable "location" {
  default = "southafricanorth"
}
variable "vnet_address_space" {
  description = "CIDR block for the VNet"
  type        = string
  default     = "10.64.128.0/18" # South Africa North VNet range

  validation {
    condition     = can(cidrhost(var.vnet_address_space, 0))
    error_message = "Must be a valid CIDR block."
  }
}