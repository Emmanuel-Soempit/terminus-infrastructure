terraform {
  required_version = "= 1.17.2"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.81.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terminus-tfstate"
    storage_account_name = "stterminustfstate1b29474"
    container_name       = "tfstate"
    key                  = "terminus.tfstate"
    use_azuread_auth     = true
  }
}
