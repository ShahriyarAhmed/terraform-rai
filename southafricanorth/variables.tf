# ===================================================================
# Variables for OUS Collector API - South Africa North
# ===================================================================

# Required Variables
# ------------------

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "raisonance_subscription_id" {
  description = "Azure subscription ID for RAIsonance resources (ACR, AKS, etc.)"
  type        = string
  sensitive   = true
  default     = "5c5a631f-d9ea-42e2-bccd-9957139cfd93"

}

variable "raisonance_global_subscription_id" {
  description = "Azure subscription ID for RAIsonance global resources (DNS, Hub infrastructure)"
  type        = string
  sensitive   = true
  default     = "680375c8-07dd-47c9-bd8a-3e0521e258c3"
}

variable "keyvault_subscription_id" {
  description = "Azure subscription ID for Key Vault resources"
  type        = string
  sensitive   = true
  default     = "47fb3f0e-f64e-42e2-be28-7781fd061b5a"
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

variable "private_dns_zone_blob" {
  description = "The Private DNS Zone for Blob Storage"
  default     = "privatelink.blob.core.windows.net"
}

variable "private_dns_zone_queue" {
  description = "The Private DNS Zone for Queue Storage"
  default     = "privatelink.queue.core.windows.net"
}

variable "private_dns_zone_database" {
  description = "The Private DNS Zone for SQL Databases"
  default     = "privatelink.database.windows.net"
}

variable "private_dns_zone_azurewebsites" {
  description = "The Private DNS Zone for Azure Web Apps"
  default     = "privatelink.azurewebsites.net"
}

variable "private_dns_zone_vault" {
  description = "The Private DNS Zone for Azure Key Vault"
  default     = "privatelink.vaultcore.azure.net"
}

variable "rg_dns_record" {
  description = "The Resource Group for DNS Records"
  default     = "rai-westus2-rg-gblinfra-prd"
}

variable "shared_key_vault_name_dev" {
  description = "The name of the shared Key Vault in the dev environment"
  default     = "rai-wus3-kv-shared-dev"
}

variable "shared_key_vault_resource_group_dev" {
  description = "The resource group of the shared Key Vault in the dev environment"
  default     = "rai-westus3-rg-shared-dev"
}

variable "shared_key_vault_name_prd" {
  description = "The name of the shared Key Vault in the production environment"
  default     = "rai-wus3-kv-shared-prd"
}

variable "shared_key_vault_resource_group_prd" {
  description = "The resource group of the shared Key Vault in the production environment"
  default     = "rai-westus3-rg-shared-prd"
}


# Network Configuration
# ---------------------

variable "vnet_address_space" {
  description = "CIDR block for the VNet"
  type        = string
  default     = "10.64.128.0/18" # South Africa North VNet range

  validation {
    condition     = can(cidrhost(var.vnet_address_space, 0))
    error_message = "Must be a valid CIDR block."
  }
}



# App Service Configuration
# -------------------------

variable "app_service_plan_sku" {
  description = "SKU for App Service Plan (B1, B2, B3, S1, S2, S3, P1v2, P2v2, P3v2, P1v3, P2v3, P3v3)"
  type        = string
  default     = "B1"

  validation {
    condition     = contains(["B1", "B2", "B3", "S1", "S2", "S3", "P1v2", "P2v2", "P3v2", "P1v3", "P2v3", "P3v3"], var.app_service_plan_sku)
    error_message = "Must be a valid App Service Plan SKU."
  }
}

# Optional Variables
# ------------------

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}