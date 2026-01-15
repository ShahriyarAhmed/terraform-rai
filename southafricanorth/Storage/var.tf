locals {
  region_code      = "san" # South Africa North
  location         = "southafricanorth"
  prefix           = "rai"
  ouscoll_app_name = "ouscoll"

  # Standard naming pattern: {prefix}-{region}-{type}-{name}-{env}
  resource_group_name = "${local.prefix}-${local.region_code}-rg-${var.environment}"
  vnet_name           = "${local.prefix}-${local.region_code}-vnet-genspoke-${var.environment}"

  # Shared Key Vault selection based on environment (using data source)
#   shared_key_vault    = var.environment == "prd" ? data.azurerm_key_vault.shared_prd : data.azurerm_key_vault.shared_dev
#   shared_key_vault_id = local.shared_key_vault.id

#   # Common tags
  common_tags = {
    Environment = var.environment
    Application = "south-africa-north-resources"
    ManagedBy   = "Terraform"
    Region      = local.location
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


variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable resource_group_name{}
variable resource_group_location{}
variable privatelink_subnet_id{}
variable privatelink_westus2_id {}
variable private_dns_zone_blob_id{}
variable "private_dns_zone_queue_id" {}