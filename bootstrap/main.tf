terraform {
  required_version = ">= 1.17.2"

  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.81.0" }
  }
}

provider "azurerm" {
  features {}
  subscription_id     = "1b294764-b0b2-4fec-accb-edaffa2cebcb"
  tenant_id           = "4b716769-2338-4ad1-8da5-c72afd8361d9"
  storage_use_azuread = true
}

resource "azurerm_resource_group" "tfstate" {
  name     = "rg-terminus-tfstate"
  location = "southafricanorth"
}

resource "azurerm_storage_account" "tfstate" {
  # checkov:skip=CKV_AZURE_33:State backend uses blob only; queue logging is not applicable
  # checkov:skip=CKV_AZURE_206:LRS is sufficient for a personal project; ZRS doubles cost
  # checkov:skip=CKV2_AZURE_33:Private endpoints out of scope for this project
  # checkov:skip=CKV2_AZURE_1:Platform-managed encryption is sufficient for a personal project
  # checkov:skip=CKV_AZURE_59:Terraform backend must be reachable from the workstation; no private endpoint configured
  name                            = "stterminustfstate1b29474"
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Premium"
  account_kind                    = "BlockBlobStorage"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false


  sas_policy {
    expiration_period = "1.00:00:00"
  }

  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }


  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "tfstate" {
  # checkov:skip=CKV2_AZURE_21:Bootstrap runs before log analytics exists; no workspace to send logs to
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "tfstate_blob_contributor" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}
