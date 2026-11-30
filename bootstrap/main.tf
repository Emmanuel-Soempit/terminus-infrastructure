terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.81.0" }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "1b294764-b0b2-4fec-accb-edaffa2cebcb"
  tenant_id       = "4b716769-2338-4ad1-8da5-c72afd8361d9"
}

resource "azurerm_resource_group" "tfstate" {
  name     = "rg-terminus-tfstate"
  location = "southafricanorth"
}

resource "azurerm_storage_account" "tfstate" {
  name                          = "stterminustfstate1b2947"
  resource_group_name           = azurerm_resource_group.tfstate.name
  location                      = azurerm_resource_group.tfstate.location
  account_tier                  = "Standard"
  account_kind                  = "StorageV2"
  account_replication_type      = "LRS"
  min_tls_version               = "TLS1_2"
  public_network_access_enabled = true
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "tfstate_blob_contributor" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}