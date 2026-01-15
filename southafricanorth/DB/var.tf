locals {
  region_code      = "san" # South Africa North
  location         = "southafricanorth"
  prefix           = "rai"
  ouscoll_app_name = "ouscoll"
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


variable "resource_group_name" {
  description = "The resource group name"
}

variable "resource_group_location" {
  description = "The resource group location"
}
variable "tenant_id" {
  
}
variable rai_san_sql_admin_username{}
variable rai_san_sql_admin_password{}
variable azurerm_private_dns_zone_db_id{}
variable rai_san_ouscoll_sqldb_user_password{}
variable rai_san_ouscoll_sqldb_user_password_value{}
variable privatelink_subnet_id{}
variable "privatelink_westus2_id" {
  
}
