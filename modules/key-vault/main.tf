resource "azurerm_key_vault" "main" {
  # checkov:skip=CKV_AZURE_109:Public network access is already disabled; network_acls redundant
  # checkov:skip=CKV2_AZURE_32:Private endpoints out of scope for this project
  name                          = var.vault_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  public_network_access_enabled = false
  tags                          = var.tags

  lifecycle {
    prevent_destroy = true
  }
}