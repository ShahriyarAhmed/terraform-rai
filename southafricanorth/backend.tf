# Backend configuration for Terraform state storage
# Using LOCAL backend for testing (state stored on local machine)
# 
# When ready for production, switch to Azure backend:
# - Uncomment the azurerm backend block below
# - Comment out or remove the local backend
# - Run: terraform init -migrate-state

# terraform {
#   backend "local" {
#     path = "terraform.tfstate"
#   }
# }

# Azure Backend (for production use)
# Uncomment when ready to migrate state to Azure Storage
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "RG-IaC"
#     storage_account_name = "saiacterraformstate"
#     container_name       = "tfstateouscoll"
#     key                  = "san.ouscolldev.terraform.tfstate"
#     subscription_id      = "5c5a631f-d9ea-42e2-bccd-9957139cfd93"
#     # Set: export ARM_ACCESS_KEY="YOUR_STORAGE_ACCOUNT_ACCESS_KEY"
#   }
# }
