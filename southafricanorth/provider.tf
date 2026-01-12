# Terraform version requirements
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.75.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.45.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

# Azure Provider Configuration - Main
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }

    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }

  subscription_id            = var.subscription_id
  skip_provider_registration = true
}

# Azure Provider Configuration - RAIsonance Subscription
provider "azurerm" {
  alias = "raisonance_subscription"

  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  subscription_id            = var.raisonance_subscription_id
  skip_provider_registration = true
}

# Azure Provider Configuration - RAIsonance Global Subscription
provider "azurerm" {
  alias = "raisonance_global_subscription"

  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  subscription_id            = var.raisonance_global_subscription_id
  skip_provider_registration = true
}

# Azure Provider Configuration - Key Vault Subscription
provider "azurerm" {
  alias = "keyvault_subscription"

  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }

  subscription_id            = var.keyvault_subscription_id
  skip_provider_registration = true
}
