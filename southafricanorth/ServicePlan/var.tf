locals {
  region_code      = "san" # South Africa North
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


variable resource_group_name{}
variable resource_group_location{}
variable sku_name{}
variable os_type{}