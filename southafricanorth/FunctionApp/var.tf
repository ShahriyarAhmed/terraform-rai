locals {
  region_code      = "san" # South Africa North
  location         = "southafricanorth"
  prefix           = "rai"
  ouscoll_app_name = "ouscoll"

  shared_key_vault    = var.environment == "prd" ? var.key_vault_shared_prd : var.key_vault_shared_dev
  shared_key_vault_id = local.shared_key_vault.id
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

variable "ouscoll_common_app_settings" {
  type = map(string)
}
variable "key_vault_shared_prd" {
  
}
variable "key_vault_shared_dev" {
  
}
variable "resource_group_name"{}
variable "resource_group_location"{}
variable "functionstorage_name"{}
variable "functionstorage_primary_access_key"{}
variable "funcapp_subnet_id"{}
variable "azurerm_storage_queue_live_slot_name"{}
variable "log_analytics_workspace_live_id" {
  
}
variable "log_analytics_workspace_staging_id" {
  
}
variable "app_service_plan_id" {
  
}

variable "acr_admin_username" {
  
}
variable "acr_keyvault_secret_ahcontainerregistry1_registry_server_password_id" {
  
}
variable "azurerm_storage_queue_staging_slot_name" {
  
}
variable "acr_admin_password" {
  
}
variable "webapp_live_slot_hostname" {
  
}
variable "webapp_staging_slot_hostname" {
  
}
variable "acr_login_server" {
  
}
variable privatelink_subnet_id{}

variable "private_dns_zone_azurewebsites_id" {
  
}